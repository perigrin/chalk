# ABOUTME: A read at a memory version that rests on a pinned node not yet made (pos() in a loop body)
# ABOUTME: is made where that node is, not before the loop. B::SoN -> chalk -> lli == perl.
use 5.42.0;
use lib 'lib', 't/lib';
use Test::Chalk;
use File::Temp qw(tempfile);
use Chalk::CodeGen::Harness::AuditProbe qw(run_probe);

my $SON = $ENV{PERL5_SON_LIB} // "$ENV{HOME}/dev/perl5-son/lib";
plan skip_all => "perl5-son not found at $SON (set PERL5_SON_LIB)" unless -f "$SON/B/SoN.pm";

# Sixth final audit, U9 (b) (ui02 ui13 un57 un58 ue84): `while ($s =~ /a/g) {
# $t .= "@{[pos($s)]}" }` gave "" for perl's "12". The join over [pos($s)] reads
# memory at the version before the loop; reads_before made it at the loop's
# entry, and with it the pos() call pinned in the body -- once, pass none.
sub verdict ($src) {
    my ( $fh, $pl ) = tempfile( SUFFIX => '.pl', UNLINK => 1 );
    print $fh $src;
    close $fh;
    return run_probe($pl);
}

for my $src (
    q{my $s = "aab"; my $t = ""; while ($s =~ /a/g) { $t .= "@{[pos($s)]}" } print "$t\n";},               # ui02
    q{my $s = "abc"; my @o; while ($s =~ /(.)/g) { push @o, "$1@{[pos $s]}" } print "@o\n";},              # ui13
    q{my $s = "aab"; my @p; while ($s =~ /a/g) { my $q = [pos($s)]; push @p, $q->[0] } print "@p\n";},     # un58
) {
    my ( $v, $why ) = verdict($src)->@*;
    is( $v, 'SAME', "perl's answer: $src" ) or diag $why;
}

done_testing;
