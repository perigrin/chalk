# ABOUTME: A call or a match in the list of sort or reverse, or a match among a hash literal's or a
# ABOUTME: list assignment's items, is in list context: each value it gives. B::SoN -> chalk -> lli == perl.
use 5.42.0;
use lib 'lib', 't/lib';
use Test::Chalk;
use File::Temp qw(tempfile);
use Chalk::CodeGen::Harness::AuditProbe qw(run_probe);

my $SON = $ENV{PERL5_SON_LIB} // "$ENV{HOME}/dev/perl5-son/lib";
plan skip_all => "perl5-son not found at $SON (set PERL5_SON_LIB)" unless -f "$SON/B/SoN.pm";

# Eighth final audit, R12 (trm34 trs262-trs277) and R13 (trs246-trs260,
# trm61): the wire says list (want=list; a match where perl's op is list),
# chalk took the call's or the match's one value -- sort and reverse were not
# among the builtins whose operands are a list, nor a hash literal's items or
# a list assignment's values other than its last among a match's.
sub verdict ($src) {
    my ( $fh, $pl ) = tempfile( SUFFIX => '.pl', UNLINK => 1 );
    print $fh $src;
    close $fh;
    return run_probe($pl);
}

for my $src (
    q{sub l { (3, 1, 2) } my @s = sort(l()); print "@s\n";},                                       # trm34
    q{sub l { (3, 1, 2) } my @s = sort { $a <=> $b } l(), 0; print "@s\n";},                       # trs265
    q{sub l { (3, 1, 2) } my @s = reverse l(); print "@s\n";},                                     # trs270
    q{sub l { (3, 1, 2) } my @s = reverse sort { $a <=> $b } l(); print "@s\n";},                  # trs271
    q{my $f = sub { (3, 1, 2) }; my @s = sort { $a <=> $b } $f->(); print "@s\n";},                # trs277
    q{my $x = "a"; my %t = (v => $x =~ /(a)/); print $t{v}, "\n";},                                # trs248
    q{my $x = "ab"; sub c { "c" } my ($p, $q) = ($x =~ /(a)/, c()); print "$p $q\n";},             # trs252
    q{my @s = sort { $a <=> $b } 5, "3abc" =~ /(\d)/; print "@s\n";},                              # trs259
    q{my @s = reverse 5, "3abc" =~ /(\d)/; print "@s\n";},                                         # trs260
) {
    my ( $v, $why ) = verdict($src)->@*;
    is( $v, 'SAME', "perl's answer: $src" ) or diag $why;
}

done_testing;
