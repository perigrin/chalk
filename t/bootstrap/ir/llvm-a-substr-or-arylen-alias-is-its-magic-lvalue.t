# ABOUTME: A substr or $#a as a foreach, map or grep item is perl's magic lvalue: a read through
# ABOUTME: the alias is the substring or last index now, a write splices the string or sets the length.
use 5.42.0;
use lib 'lib', 't/lib';
use Test::Chalk;
use File::Temp qw(tempfile);
use Chalk::CodeGen::Harness::AuditProbe qw(run_probe);

my $SON = $ENV{PERL5_SON_LIB} // "$ENV{HOME}/dev/perl5-son/lib";
plan skip_all => "perl5-son not found at $SON (set PERL5_SON_LIB)" unless -f "$SON/B/SoN.pm";

# Audit 8 (trb804), audit 3 N11; producer docs/research/2026-12-06-a-magic-lvalue-place.md.
sub verdict ($src) {
    my ( $fh, $pl ) = tempfile( SUFFIX => '.pl', UNLINK => 1 );
    print $fh $src;
    close $fh;
    return run_probe($pl);
}
for my $p (qw(ttrb804 ttrk0838 ttrk0839 ttrk0840 ttrk0846 ttrk1330 ttrk1332 ttrc351 ttrc375)) {
    my ( $v, $why ) = run_probe("t/data/audit-probes/$p.pl")->@*;
    is( $v, 'SAME', "perl's answer: probe $p" ) or diag $why;
}
for my $src (
    # foreach: substr 2- and 3-argument, negative offset, assigned, two items of one string
    q{my $x = "abc"; for (substr($x, 1)) { $_ = "Z" } print "$x\n";},
    q{my $x = "abcdef"; for (substr($x, -2)) { $_ = "Z"; $_ .= "W" } print "$x\n";},
    q{my $x = "ab"; for my $e (substr($x, 0, 1), substr($x, 1, 1)) { $e = "[$e]" } print "$x\n";},
    q{my $x = "abc"; $_ .= "!" for (substr($x, 0, 1) = "zz"); print "$x\n";},
    q{our $g = "hello"; for (substr($g, 1, 3)) { print "$_\n"; $_ = uc; print "$_ $g\n" }},
    q{my $x = "abc"; for (substr($x, 0, 1, "Q")) { $_ .= "!" } print "$x\n";},
    # map and grep
    q{my $x = "abcdef"; my @m = map { $_ = uc; 1 } substr($x, 1, 2), substr($x, 4); print "$x @m\n";},
    q{my $x = "abcdef"; my $n = grep { s/b/BB/ } substr($x, 0, 3); print "$x $n\n";},
    q{my $x = "abcdef"; print join(",", map { $_ .= "!"; $_ } substr($x, 0, 1), substr($x, 2, 1)), " $x\n";},
    # a store through it moves its length (and a negative offset): the next read and store see it
    q{my $x = "abcdef"; for (substr($x, 1, 2)) { $_ = "Z"; $_ .= "W" } print "$x\n";},
    q{my $x = "abcdef"; for my $e (substr($x, -2)) { $e = "Z"; $e .= "W" } print "$x\n";},
    q{my $x = "abcdef"; for my $i (1 .. 2) { for my $e (substr($x, 1, 2)) { $e = "Z$i"; $e .= "W" } } print "$x\n";},
    # read where it is read: after the body or a sub changes the string
    q{my $x = "abc"; sub c { $x = "QQQ" } sub r { print "[$_]\n" } for (substr($x, 0, 1)) { c(); r() }},
    q{our $x = "abc"; sub r { print "[$_]\n" } for (substr($x, 0, 1)) { $x = "XYZ"; r() }},
    q{my $x = "abc"; for my $e (substr($x, 1)) { $x = "zzzz"; print "$e\n"; }},
    q{my $x = "abc"; sub c { $x = "QQQ" } for (substr($x, 0, 1) = "z") { c(); print "$_\n" }},
    q{my $x = "abc"; sub g { $_[0] = "ZZ" } for my $e (substr($x, 1, 1)) { g($e) } print "$x\n";},
    # $#a
    q{my @a = (1, 2, 3); for ($#a) { $_ = 0 } print scalar(@a), "\n";},
    q{our @a = (1, 2, 3); my @m = map { $_-- } $#a; print "@a|@m\n";},
    q{my $r = [1, 2]; $_ = 4 for $#$r; print scalar(@$r), "\n";},
    q{my @a = (1, 2); for my $e ($#a) { push @a, 3; print "$e\n" }},
    q{my @a = (1, 2); for ($#a) { pop @a; print "$_\n" }},
    q{my @a = (1, 2, 3); for my $e ($#a, $#a) { $e = 5 } print scalar(@a), "\n";},
    q{my @a = (1, 2, 3); sub h { $_[0] = 0 } for my $e ($#a) { h($e) } print scalar(@a), "\n";},
) {
    my ( $v, $why ) = verdict($src)->@*;
    is( $v, 'SAME', "perl's answer: $src" ) or diag $why;
}
# OUTSIDE THE STRING a read stops by name, as a substr read does (perl warns)
{
    my ( $v, $why ) = verdict(q{my $x = "abc"; for my $e (substr($x, 1)) { $x = ""; print defined $e ? "d" : "u", "\n" }})->@*;
    is( $v, 'LOUD', 'a substr alias read outside its string: stopped by name' ) or diag $why;
}
# WHAT HAS NO PLACE stays refused by name
for my $c (
    [ q{my @a = ("abc"); for (substr($a[0], 0, 1)) { $_ = "Z" } print "@a\n";}, qr/substr of other than a scalar variable/ ],
    [ q{my @a = (1, 2); for my $e ($#a) { @a = (); print "$e\n" }}, qr/\$#a of a `my` array assigned whole/ ],
) {
    my ( $v, $why ) = verdict( $c->[0] )->@*;
    ok( $v eq 'REFUSED' && $why =~ $c->[1], "refused by name: $c->[0]" ) or diag "$v $why";
}
done_testing;
