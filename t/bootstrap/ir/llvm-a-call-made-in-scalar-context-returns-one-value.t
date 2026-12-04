# ABOUTME: A sub ending in `my $v = e0()` or `scalar(e0())` returns one value, the call's scalar,
# ABOUTME: alone or merged with an early return: B::SoN's want=scalar. B::SoN -> chalk -> lli == perl.
use 5.42.0;
use lib 'lib', 't/lib';
use Test::Chalk;
use File::Temp qw(tempfile);
use Chalk::CodeGen::Harness::AuditProbe qw(run_probe);

my $SON = $ENV{PERL5_SON_LIB} // "$ENV{HOME}/dev/perl5-son/lib";
plan skip_all => "perl5-son not found at $SON (set PERL5_SON_LIB)" unless -f "$SON/B/SoN.pm";

# Eighth final audit, R14 (trs279-trs290, trd0766-trd0849): the wire is
# Return [Call e0 want=scalar]; chalk handed the call on as a tail call, in
# its caller's context, and a list caller got e0's empty list (or e2's two).
sub verdict ($src) {
    my ( $fh, $pl ) = tempfile( SUFFIX => '.pl', UNLINK => 1 );
    print $fh $src;
    close $fh;
    return run_probe($pl);
}

for my $src (
    q{sub c1 { my $v = e0() } sub e0 { () } my @a = c1(); print scalar(@a), "\n";},                       # trs280
    q{sub c1 { my $v = e2() } sub e2 { (4, 5) } my @a = c1(); print scalar(@a), "@a\n";},                 # trs285
    q{sub c1 { scalar(e2()) } sub e2 { (4, 5) } my @a = c1(); print scalar(@a), "@a\n";},                 # trs289
    q{sub c1 { our $g = e0() } sub e0 { () } my @a = c1(); print scalar(@a), "\n";},                      # trs284
    q{sub e0 { () } sub c1 { my $x = shift; return "t" if $x; my $v = e0() } my @a = c1(0); print scalar(@a), ":", join(",", map { $_ // "u" } @a), "\n";},   # trd0766
    q{sub e0 { () } sub c1 { my $x = shift; return "t" if $x; scalar(e0()) } print "[", join(",", map { $_ // "u" } c1(0), c1(1)), "]\n";},                      # trd0844
    q{sub e2 { (4, 5) } sub c1 { my $x = shift; return "t" if $x; e2() } my @a = c1(0); print scalar(@a), "\n";},   # (a tail call: its list)
) {
    my ( $v, $why ) = verdict($src)->@*;
    is( $v, 'SAME', "perl's answer: $src" ) or diag $why;
}

done_testing;
