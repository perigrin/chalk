# ABOUTME: An object whose class may reach a DESTROY or AUTOLOAD, and a `my` aggregate a sub also
# ABOUTME: reaches read whole before a call, are refused by name, never answered wrong (audit 2026-11-22).
use 5.42.0;
use lib 'lib', 't/lib';
use Test::Chalk;
use Chalk::Test::Temp;
use Chalk::CodeGen::Harness::AuditProbe qw(run_probe);

my $SON = $ENV{PERL5_SON_LIB} // "$ENV{HOME}/dev/perl5-son/lib";
plan skip_all => "perl5-son not found at $SON (set PERL5_SON_LIB)" unless -f "$SON/B/SoN.pm";

# W8: the refusal matched a bless whose constant class was the DESTROY's own
# package; one reached by @ISA or AUTOLOAD printed nothing for it. W10: a
# `my` array a closure or sub also reaches, flattened beside a call that
# grows it, was read after the call.
sub verdict ($src) {
    my ( $fh, $pl ) = Chalk::Test::Temp->file('.pl');
    print $fh $src;
    close $fh;
    return run_probe($pl);
}

for my $case (
    [ q{package B1; sub DESTROY { print "d\n" } package K; our @ISA = ("B1"); package main; { my $x = bless {}, "K"; } print "e\n";}, 'aum62: DESTROY by inheritance' ],
    [ q{package P; sub AUTOLOAD { print "auto\n" } package main; { my $x = bless {}, "P"; } print "e\n";}, 'aum61: DESTROY through AUTOLOAD' ],
    [ q{my @a=(1); my $f = sub { push @a, 2; 0 }; my @c = (@a, $f->()); print "@c\n";}, 'aum40: a closure grows it' ],
    [ q{my @a=(1); sub w { push @a, 2; 0 } my @c = (@a, w(), @a); print "@c\n";}, 'aum42: a named sub grows it' ],
    [ q{my %h=(a=>1); my $f = sub { $h{b} = 2; 0 }; my @c = (%h, $f->()); print scalar(@c), "\n";}, 'aum43: a hash' ],
) {
    my ( $src, $what ) = @$case;
    my ( $v, $why ) = verdict($src)->@*;
    like( $v, qr/\A(?:SAME|REFUSED)\z/, "$what: perl's output, or refused by name" ) or diag "$v $why";
}

# W10 narrowed (audit 8, R9): a call that cannot reach the aggregate (a sub
# that names no aggregate of its name, calling none that does), or one the
# aggregate is read after (B::SoN read it again: the call only stores into
# its elements, which perl's list holds) -- perl's answer.
for my $src (
    q{my @x = (1, 2); sub three { 3 } sub r { do { (@x, three()) } } print join(",", r()), "\n";},
    q{my @x = (1, 2); sub c { $x[1] = 9; "c" } sub r { do { (@x, c()) } } print join(",", r()), "\n";},
    q{my %h = (a => 1); sub c { $h{a} = 9; "c" } sub r { do { (values %h, c()) } } print join(",", r()), "\n";},
    q{my @x = (1, 2); sub three { 3 } sub mid { three() } sub r { (@x, mid()) } print join(",", r()), "\n";},
) {
    my ( $v, $why ) = verdict($src)->@*;
    is( $v, 'SAME', "perl's answer: $src" ) or diag $why;
}
# (tra158: a `my` hash flattened in a sub the walk holds no literal of: the
# store may be of a new key, which perl's list never held -- its keys then,
# each with its value now: a key/value slice, B::SoN's Slice kind kvhash)
for my $src (
    q{my %h = (a => 1); sub c { $h{a} = 9; "c" } sub r { do { (%h, c()) } } print join(",", r()), "\n";},
    q{my %h = (a => 1); sub c { $h{b} = 2; "c" } sub r { (%h, c()) } print join(",", r()), "\n";},
    q{my %h = (a => 1); sub c { $h{a} = 5; $h{b} = 2; "c" } sub r { (%h, c()) } my @l = r(); print "@l ", scalar(keys %h), "\n";},
) {
    my ( $v, $why ) = verdict($src)->@*;
    is( $v, 'SAME', "perl's answer, a key/value slice: $src" ) or diag $why;
}
# (an element of it whose key is a call's value: perl runs the call, then
# looks the key up -- as T2 does -- and nothing is flattened; Harness::LLI's
# `$version_of{ $class->path } //= ...` was refused)
for my $src (
    q{my %v; sub p { "x" } sub ver { return $v{ p() } //= do { 7 } } print ver(), ver(), "\n";},
    q{my %h; sub k { $h{x} = 1; "x" } sub r { $h{ k() } //= 5 } print r(), " ", $h{x}, "\n";},
    q{my @a = (1, 2); sub i { push @a, 3; 2 } sub r { $a[ i() ] } print r(), "\n";},
    q{my %h; sub k { $h{x} = 1; "x" } sub r { exists $h{ k() } ? "y" : "n" } print r(), "\n";},
    q{my @a = (1, 2); sub i { push @a, 3; 2 } sub r { exists $a[ i() ] ? "y" : "n" } print r(), "\n";},
    # (what a push, an unshift or a splice changes is not flattened: the call runs, then the array is changed)
    q{my @a = (1); sub g { push @a, 2; return (8, 9) } sub r { push @a, g(); return "@a" } print r(), "\n";},
    q{my @a = (1); sub g { push @a, 2; return 8 } sub r { splice @a, 1, 0, g(); return "@a" } print r(), "\n";},
    q{my %h = (x => 1); sub k { return "x" } sub r { return 0 unless $h{ k() } && k() eq "x"; return 1 } print r(), "\n";},
    q{my %h = (y => 1); sub k { $h{x} = 5; "x" } sub r { delete $h{ k() } } print r(), " ", join(",", keys %h), "\n";},
) {
    my ( $v, $why ) = verdict($src)->@*;
    is( $v, 'SAME', "perl's answer, an element keyed by a call: $src" ) or diag $why;
}
# (a call that reaches it through another is still refused where it grows it)
{
    my ( $v, $why ) = verdict(q{my @a = (1); sub g { push @a, 2; 0 } sub w { g() } my @c = (@a, w()); print "@c\n";})->@*;
    like( $v, qr/\A(?:SAME|REFUSED)\z/, 'a call reaching it through another: perl\'s output, or refused' ) or diag "$v $why";
}

done_testing;
