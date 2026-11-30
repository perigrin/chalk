# ABOUTME: m//g in list context starts where pos() is and leaves pos() undef after (perl's
# ABOUTME: pp_match: its last try fails); m//gc there is refused by name. B::SoN -> chalk -> lli == perl.
use 5.42.0;
use lib 'lib', 't/lib';
use Test::Chalk;
use File::Temp qw(tempfile);
use Chalk::CodeGen::Harness::AuditProbe qw(run_probe);

my $SON = $ENV{PERL5_SON_LIB} // "$ENV{HOME}/dev/perl5-son/lib";
plan skip_all => "perl5-son not found at $SON (set PERL5_SON_LIB)" unless -f "$SON/B/SoN.pm";

# Sixth final audit, U9 (c) (un64 un65 ui11): `pos($s) = 1; my @m = $s =~ /a/g`
# gave 2 matches and pos defined, for perl's 1 and undef -- T2's list /g
# began at 0 and left pos() as it was. (The wire's order is right.)
sub verdict ($src) {
    my ( $fh, $pl ) = tempfile( SUFFIX => '.pl', UNLINK => 1 );
    print $fh $src;
    close $fh;
    return run_probe($pl);
}

for my $src (
    q{my $s = "aab"; pos($s) = 1; my @m = $s =~ /a/g; print scalar(@m), defined pos($s) ? "d" : "u", "\n";},   # un65
    q{my $s = "aab"; $s =~ /a/g; my @m = $s =~ /b/g; print defined pos($s) ? "d" : "u", scalar(@m), "\n";},     # un64
    q{my $s = "a1b2"; my @m = $s =~ /(\d)/g; print "@m\n";},
) {
    my ( $v, $why ) = verdict($src)->@*;
    is( $v, 'SAME', "perl's answer: $src" ) or diag $why;
}
my ( $v, $why ) = verdict(q{my $s = "aab"; $s =~ /a/g; my @m = $s =~ /a/gc; print pos($s), scalar(@m), "\n";})->@*;
is( $v, 'REFUSED', 'a list m//gc: refused' );
like( $why, qr/m\/\/gc in list context/, '...by name' );

done_testing;
