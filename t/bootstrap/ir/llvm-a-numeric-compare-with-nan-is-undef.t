# ABOUTME: `<=>` with a NaN operand is undef (perl's pp_ncmp), not 0: defined() of it is false and
# ABOUTME: it prints as "". Ordered operands still give -1, 0 or 1. B::SoN -> chalk -> lli == perl.
use 5.42.0;
use lib 'lib', 't/lib';
use Test::Chalk;
use File::Temp qw(tempfile);
use Chalk::CodeGen::Harness::AuditProbe qw(run_probe);

my $SON = $ENV{PERL5_SON_LIB} // "$ENV{HOME}/dev/perl5-son/lib";
plan skip_all => "perl5-son not found at $SON (set PERL5_SON_LIB)" unless -f "$SON/B/SoN.pm";

# Sixth final audit, U19 (ua69 uh35 uh36 uh38): `defined("nan" + 0 <=> 1)` was
# true -- T2 made <=> (x > y) - (x < y), 0 for a NaN.
sub verdict ($src) {
    my ( $fh, $pl ) = tempfile( SUFFIX => '.pl', UNLINK => 1 );
    print $fh $src;
    close $fh;
    return run_probe($pl);
}

for my $src (
    q{my $n = "nan" + 0; my $r = $n <=> 1; print defined $r ? "d" : "u", "\n";},                           # uh35
    q{my $n = 9**9**9 / 9**9**9; print defined($n <=> $n) ? "d" : "u", "[", ($n <=> 1), "]\n";},            # uh36
    q{my $n = "nan" + 0; my @c = map { defined($_ <=> $n) ? "d" : "u" } 1, 2; print "@c\n";},               # uh38
    q{my ($x, $y) = (1.5, 2); print $x <=> $y, $y <=> $x, $x <=> $x, defined($x <=> $y) ? "d" : "u", "\n";},
    q{my @a = sort { $a <=> $b } (3, 1.5, 2); print "@a\n";},
) {
    my ( $v, $why ) = verdict($src)->@*;
    is( $v, 'SAME', "perl's answer: $src" ) or diag $why;
}

done_testing;
