# ABOUTME: `use overload` with a method name as the handler: resolved as a method on the operand's
# ABOUTME: class (its MRO), swapped as perl passes it; `""` stringifies, numifies and tests truth (R25).
use 5.42.0;
use lib 'lib', 't/lib';
use Test::Chalk;
use File::Temp qw(tempfile);

my $SON = $ENV{PERL5_SON_LIB} // "$ENV{HOME}/dev/perl5-son/lib";
use Chalk::CodeGen::Harness::LLI;
my $LLI = Chalk::CodeGen::Harness::LLI->lli;
plan skip_all => "perl5-son not found at $SON (set PERL5_SON_LIB)" unless -f "$SON/B/SoN.pm";
require Chalk::CodeGen::Pipeline;

# run($cmd) -> [stdout, stderr, exit code]
sub run ($cmd) {
    my (undef, $ef) = tempfile(UNLINK => 1);
    my $out = qx($cmd 2>$ef);
    my $code = $? >> 8;
    my $err = do { local (@ARGV, $/) = $ef; <> } // '';
    return [ $out, $err, $code ];
}

# lower($src) -> (ll or undef, the .pl, why): through T2 alone
sub lower ($src) {
    my ($fh, $pl) = tempfile(SUFFIX => '.pl', UNLINK => 1);
    print $fh $src; close $fh;
    my $json = qx($^X -I$SON -MO=-q,SoN,json $pl 2>/dev/null);
    my $select = sub ($graphs, $mop) { my $g = $graphs->{'main::__PROGRAM__'} or return (); ([ 'main::__PROGRAM__', $g->returns->[0] ]) };
    my ($units, undef, undef, $err) = Chalk::CodeGen::Pipeline->new->run_detail($json, $select, program_mode => 1);
    my $u = $units->[0] // {};
    my $ll = !$err && $u->{ok} && ( $u->{path} // '' ) eq 't2' ? $u->{ll} : undef;
    return ($ll, $pl, $err // $u->{path_why} // $u->{err});
}

# as_perl([src, name], ...): each through T2 alone, its output, message and exit code perl's.
sub as_perl (@cases) {
    for my $case (@cases) {
        my ($src, $name) = @$case;
        my ($ll, $pl, $why) = lower($src);
        ok(defined $ll, "$name: lowered through T2") or diag $why;
        next unless defined $ll;
        my ($lf, $llp) = tempfile(SUFFIX => '.ll', UNLINK => 1);
        print $lf $ll; close $lf;
        my $got  = run("timeout 20 $LLI $llp");
        my $want = run("$^X $pl");
        is($got->[0], $want->[0], "$name: perl's output");
        is($got->[1], $want->[1], "$name: perl's message");
        is($got->[2], $want->[2], "$name: perl's exit code");
    }
}

my $V = q{package V; use overload '+' => "add", '-' => "minus", '""' => "str"; sub add { "V::add" } sub minus { my ($s, $o, $sw) = @_; $sw ? "r$o" : "l$o" } sub str { "S" } sub new { bless {}, shift } package W; our @ISA = "V"; sub add { "W::add" } package main; };
as_perl(
    [ q{package V; use overload '+' => "add"; sub add { "V::add" } sub new { bless {}, shift } package main; print V->new + 1, "\n";}, 'trs374: a method name' ],
    [ q{package V; use overload '+' => "add"; sub add { "V::add" } sub new { bless {}, shift } package W; our @ISA = "V"; sub add { "W::add" } package main; print W->new + 1, "\n";}, 'tro31: resolved on the object\'s class' ],
    [ q{package V; use overload '""' => "str"; sub str { "S" } sub new { bless {}, shift } package main; print V->new . "", "\n";}, 'trs375: `""` for a concat' ],
    [ $V . q{my $o = V->new; my $w = W->new; print $o + 1, " ", $w + 1, " ", $o - 2, " ", 3 - $o, " $o $w\n";}, 'swapped, inherited, interpolated' ],
    [ $V . q{my $x = $ENV{NOPE} // "4"; print $x * 3, " ", $x - 1, " ", $x + 0.5, "\n";}, 'what is no object: the op' ],
    [ q{package N; use overload '""' => "str", fallback => 1; sub str { $_[0]{v} } sub new { bless { v => $_[1] }, $_[0] } package main; my $z = N->new(""); my $f = N->new("5"); print $f + 1, " ", ($z ? "t" : "f"), ($f ? "t" : "f"), " ", $f eq "5" ? "eq" : "ne", " $f\n";}, 'fallback => 1: `""` numifies, compares, is the truth' ],
    [ q{package N; use overload '""' => "str"; sub str { $_[0]{v} } sub new { bless { v => $_[1] }, $_[0] } package main; my $z = N->new(""); my $f = N->new("5"); print(($z ? "t" : "f"), ($f ? "t" : "f"), " [$f]", length($f), "\n");}, 'no fallback: `""` is the string and the truth' ],
    [ q{package V; use overload '+' => "add", fallback => 1; sub add { "A" } sub new { bless {}, shift } package main; my $o = V->new; print ref($o), " ", ($o ? "t" : "f"), " ", ("$o" =~ /\AV=HASH/ ? "addr" : "no"), " ", $o + 1, "\n";}, 'fallback => 1, no conversion: the reference\'s own' ],
);
# NO HANDLER AND NO FALLBACK: perl dies ("Operation ... no method found");
# T2 stops loudly -- never a plain op's answer.
for my $src (
    q{package N; use overload '""' => "str"; sub str { "5" } sub new { bless {}, shift } package main; my $f = N->new; print "a\n"; print $f + 1, "\n";},
    q{package V; use overload '+' => "add"; sub add { "A" } sub new { bless {}, shift } package main; my $o = V->new; print "a\n"; print "[$o]\n";},
    q{package V; use overload '+' => "add"; sub add { "A" } sub new { bless {}, shift } package main; my $o = V->new; print "a\n"; print $o - 1, "\n";},
) {
    my ($ll, $pl, $why) = lower($src);
    ok(defined $ll, "lowered: $src") or diag $why;
    next unless defined $ll;
    my ($lf, $llp) = tempfile(SUFFIX => '.ll', UNLINK => 1);
    print $lf $ll; close $lf;
    my $got = run("timeout 20 $LLI $llp");
    like($got->[1], qr/refused at run time: an operation on an object whose class overloads it by no method/, '... a loud stop where perl dies');
    is($got->[0], "a\n", '... after what ran before');
}
done_testing;
