# ABOUTME: A call of a sub that returns one value, passed to a sub with an
# ABOUTME: optional parameter, is one argument: B::SoN -> chalk -> lli == perl.
use 5.42.0;
use lib 'lib', 't/lib';
use Test::Chalk;
use Chalk::Test::Temp;
use Chalk::CodeGen::Harness::AuditProbe qw(run_probe);

my $SON = $ENV{PERL5_SON_LIB} // "$ENV{HOME}/dev/perl5-son/lib";
plan skip_all => "perl5-son not found at $SON (set PERL5_SON_LIB)" unless -f "$SON/B/SoN.pm";

# ITS COUNT IS KNOWN: the callee T2 made returns no list. Refused as "a list
# (its count unknown)" before -- chalk's tests write
# `is_deeply( read_baseline($f), {...}, $name )`. A sub returning a list
# stays refused.
sub verdict ($src) {
    my ( $fh, $pl ) = Chalk::Test::Temp->file('.pl');
    print $fh $src;
    close $fh;
    return run_probe($pl);
}

for my $case (
    [ q{sub one { return [1] } sub f ($x, $y, $n = "d") { print scalar(@$x), " $y $n\n" } f(one(), 2); f(one(), 2, "n");}, 'SAME', 'one value, a default and not' ],
    [ q{sub none { return } sub f ($x, $y = "d") { print "$x $y\n" } f(none(), 2);}, 'REFUSED', 'a bare return (no value in a list): refused' ],
    [ q{sub maybe ($k) { return if $k; 5 } sub f ($x, $y = "d") { print "$x $y\n" } f(maybe(@ARGV + 1), 2);}, 'REFUSED', 'a bare return on one path: refused' ],
    [ q{sub many { return (1, 2) } sub f ($x, $y = 0, $n = "d") { print "$x $y $n\n" } f(many());}, 'REFUSED', 'a list: refused' ],
) {
    my ( $src, $want, $what ) = @$case;
    my ( $v, $why ) = verdict("use v5.36;\n$src")->@*;
    is( $v, $want, $what ) or diag "$v $why";
}

done_testing;
