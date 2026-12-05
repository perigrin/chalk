# ABOUTME: A list assignment read as a list is its targets as lvalues after the store: in map's or
# ABOUTME: foreach's list, as a call's argument, under `\`, counted. B::SoN -> chalk -> lli == perl.
use 5.42.0;
use lib 'lib', 't/lib';
use Test::Chalk;
use File::Temp qw(tempfile);
use Chalk::CodeGen::Harness::AuditProbe qw(run_probe);

my $SON = $ENV{PERL5_SON_LIB} // "$ENV{HOME}/dev/perl5-son/lib";
plan skip_all => "perl5-son not found at $SON (set PERL5_SON_LIB)" unless -f "$SON/B/SoN.pm";

# Eighth final audit, R8 R17 R18 (producer docs/research/
# 2026-12-05-list-assign-targets-and-the-caller-s-context.md, part 1).
sub verdict ($src) {
    my ( $fh, $pl ) = tempfile( SUFFIX => '.pl', UNLINK => 1 );
    print $fh $src;
    close $fh;
    return run_probe($pl);
}
my $P = 'my $x = 1; my $y = 5; my @a = (1, 2); my %h = (k => 1); sub f { join(",", map { $_ // "u" } @_) } ';
for my $src (
    q{my $x = 1; my $y = 5; sub f { join(",", @_) } print f($x, (($x, $y) = ($y, $x), $x)), "\n";},          # trs206
    q{my $x = 1; my $y = 5; sub f { join(",", @_) } print f((($y, $x) = split(/,/, "7,8"))), "\n";},          # trs214
    q{my $x = 1; my $y = 5; sub f { join(",", @_) } print f(my ($p, $q) = split(/,/, "7,8")), "\n";},         # trs215
    q{my $x = 1; my $y = 5; my @m = map { $_ . "m" } (($y, $x) = split(/,/, "7,8")); print "@m\n";},          # trs216
    q{my $x = 1; my $y = 5; sub two { (7, 8) } my @m = map { $_ . "m" } (($y, $x) = two()); print "@m\n";},   # trs218
    q{my $x = 1; my $y = 5; for my $e (($y, $x) = split(/,/, "7,8")) { print "$e," } print "\n";},            # trs221
    q{my %h = (k => 1); my @m = map { $_ . "m" } (%h = (k => 7)); print "@m\n";},                             # trs226
    q{my $x = 1; my $y = 5; my $n = () = (($x, undef, $y) = (7, 8, 9)); print "$n\n";},                       # trs222
    q{my $x = 1; my $n = () = ((undef, $x) = (7, 8)); my $m = () = ((undef) = (1, 2, 3)); print "$n$m\n";},   # trs224
    q{my @a = (1, 2); my $rf = \(@a = (7, 8)); print ref($rf), "\n";},                                        # trs229
    $P . q{print f($y, (($y, $x) = split(/,/, "7,8")), $y), "|$x $y @a\n";},                                 # trb598
    $P . q{print f($y, (($x, $y) = ($y, $x), $x), $y), "|$x $y @a\n";},                                      # trb815
    $P . q{for my $e ($x, (($x, $y) = ($y, $x))) { print "$e," } print "|$x $y @a\n";},                       # trb010
    $P . q{print f(((my $z, $x) = (3, 4)), $x), "|$x $y @a\n";},                                             # trb259
    q{my ($x, $y) = (1, 2); for my $e (($x, $y) = (3, 4)) { $e .= "!" } print "$x $y\n";},                   # the targets, as lvalues
    q{my ($x, $y) = (1, 2); my @r = \(($x, $y) = (3, 4)); ${$r[0]} = 9; print scalar(@r), "$x $y\n";},      # refs to the targets
) {
    my ( $v, $why ) = verdict($src)->@*;
    is( $v, 'SAME', "perl's answer: $src" ) or diag $why;
}

done_testing;
