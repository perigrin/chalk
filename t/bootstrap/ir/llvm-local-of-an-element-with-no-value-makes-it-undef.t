# ABOUTME: `local $x{k};` with no value on a `my` hash or array element makes the element undef (it exists):
# ABOUTME: perl's answer. B::SoN -> chalk -> lli == perl.
use 5.42.0;
use lib 'lib', 't/lib';
use Test::Chalk;
use File::Temp qw(tempfile);
use Chalk::CodeGen::Harness::AuditProbe qw(run_probe);

my $SON = $ENV{PERL5_SON_LIB} // "$ENV{HOME}/dev/perl5-son/lib";
plan skip_all => "perl5-son not found at $SON (set PERL5_SON_LIB)" unless -f "$SON/B/SoN.pm";

# Eighth final audit, R21: `my %x = (k => 1); local $x{k}; print $x{k}++ // "u"`
# printed 1 for perl's 0; `my @a; local $a[5]; print scalar(@a)` 0 for 6. At
# program scope the element's restore is at the end, so B::SoN made no
# restore -- and no store: the wire had no node for the `local`.
sub verdict ($src) {
    my ( $fh, $pl ) = tempfile( SUFFIX => '.pl', UNLINK => 1 );
    print $fh $src;
    close $fh;
    return run_probe($pl);
}

for my $src (
    q{my %x = (k => 1); local $x{k}; print "<", ($x{k}++ // "u"), ">\n";},                   # trh855
    q{my %x = (k => 1); local $x{k}; $x{k} -= 1; print $x{k} // "u", "\n";},                 # trh862
    q{use strict; my %h; local $h{a}; print exists $h{a} ? "e" : "n", "\n";},                # tri1799
    q{use strict; my @a; local $a[5]; print scalar(@a), "\n";},                              # tri1812
    q{my %x = (k => 1); local $x{k}; sub f { join ",", map { $_ // "u" } @_ } print f($x{k}, $x{k}++), "\n";},   # trh850
    q{my %x = (k => 1); local $x{k}; $x{k}-- for 1 .. 3; print $x{k} // "u", "\n";},                                # trh860
    # (with a value, or in a list assignment)
    q{my %x = (k => 1); local $x{k} = 5; print $x{k}, "\n";},
    q{my %x = (k => 1); local ($x{a}, $x{k}) = (5, 6); print "$x{a}$x{k}\n";},
    q{our @x = (1); sub f { join ",", map { $_ // "u" } @_ } print f(local($x[0]), $x[0] = 9), "@x\n";},   # tp10: a package array's
) {
    my ( $v, $why ) = verdict($src)->@*;
    is( $v, 'SAME', "perl's answer: $src" ) or diag $why;
}
# (a `local` under ?: is another rule's refusal; perl's answer or that refusal)
{
    my ( $v, $why ) = verdict(q{my %x = (k => 1); print defined(local $x{k}) ? "d" : "u", defined $x{k} ? "d" : "u", "\n";})->@*;
    ok( $v eq 'SAME' || $v eq 'REFUSED' && $why =~ /under a condition/, 'defined(local $x{k}) under ?:' ) or diag "$v $why";
}

done_testing;
