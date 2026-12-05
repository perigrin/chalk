# ABOUTME: `\substr(...)` and `\(substr(...) = ...)` are perl's LVALUE reference: ref says LVALUE, a
# ABOUTME: read through it is the substring now; a write through it is refused at run time, by name.
use 5.42.0;
use lib 'lib', 't/lib';
use Test::Chalk;
use File::Temp qw(tempfile);
use Chalk::CodeGen::Harness::AuditProbe qw(run_probe);

my $SON = $ENV{PERL5_SON_LIB} // "$ENV{HOME}/dev/perl5-son/lib";
plan skip_all => "perl5-son not found at $SON (set PERL5_SON_LIB)" unless -f "$SON/B/SoN.pm";

# Audit 8, R18 (trb812); producer docs/research/2026-12-05-an-lvalue-reference.md.
sub verdict ($src) {
    my ( $fh, $pl ) = tempfile( SUFFIX => '.pl', UNLINK => 1 );
    print $fh $src;
    close $fh;
    return run_probe($pl);
}
for my $src (
    q{my $x = 1; my $y = 5; my $rf = \((substr($x, 0, 1) = "z")); print ref($rf), "|$x $y\n";},
    q{my $s = "abc"; my $r = \substr($s, 1, 1); print ref($r), $$r, "\n"; $s = "xyz"; print $$r, "\n";},
    q{our $g = "abcd"; my $r = \substr($g, 1); print ref($r), " ", $$r, "\n";},
    q{my $x = "hello"; my $r = \((substr($x, 1, 3) = "EY")); print $$r, " $x ", ( $r ? "t" : "f" ), "\n";},
    q{use Scalar::Util qw(reftype); my $s = "abc"; my $r = \substr($s, 0, 2); print reftype($r), "\n";},
) {
    my ( $v, $why ) = verdict($src)->@*;
    is( $v, 'SAME', "perl's answer: $src" ) or diag $why;
}
# (a write through it: refused when it runs, never a wrong answer)
{
    my ( $v, $why ) = verdict(q{my $s = "abc"; my $r = \substr($s, 1, 1); $$r = "Q"; print "$s\n";})->@*;
    like( "$v $why", qr/\A(?:SAME |LOUD .*a write through an LVALUE reference|REFUSED )/, 'a write through it: perl\'s answer or refused' );
}
done_testing;
