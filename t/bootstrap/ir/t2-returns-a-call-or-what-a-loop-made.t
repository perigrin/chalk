# ABOUTME: A sub that returns a call's value on one way and on another a variable that a loop
# ABOUTME: built up: compiled by T2, it prints what perl prints, in scalar and in list context.
use 5.42.0;
use utf8;
use lib 'lib', 't/lib';
use Test::More;
use Chalk::Test::Temp;
use Chalk::CodeGen::Harness::TapDiff;

sub same ( $name, $source ) {
    my ( $fh, $path ) = Chalk::Test::Temp->file('.pl');
    print $fh "use v5.42;\n$source";
    close $fh;
    my $got = Chalk::CodeGen::Harness::TapDiff->compare( $path, inc => [] );
    is( $got->{verdict}, 'SAME', $name ) or diag $got->{why};
}

my $pair = 'sub pair { return wantarray ? (7, 8) : 9 }';
my $both = 'for my $n (0 .. 3) { my $one = f($n); my @all = f($n); say "$n: $one | @all" }';

same( 'a loop that joins calls', <<~"E" );
    $pair
    sub add (\$x, \$y) { return \$x + \$y }
    sub f (\$n) { return pair() if \$n == 1; my \$all = 0; for my \$i (1 .. \$n) { \$all = add(\$all, \$i) } return \$all }
    $both
    E
same( 'begun by a choice', <<~"E" );
    $pair
    sub add (\$x, \$y) { return \$x . \$y }
    sub f (\$n) { return pair() if \$n == 1; my \$all = \$n > 2 ? 'big' : pair(); for my \$i (1 .. \$n) { \$all = add(\$all, \$i) } return \$all }
    $both
    E
same( 'in a loop in a loop', <<~"E" );
    $pair
    sub f (\$n) { return pair() if \$n == 1; my \$all = ''; for my \$i (1 .. \$n) { for my \$j (1 .. \$i) { \$all = "\$all\$j" } } return \$all }
    $both
    E
same( 'a reference, counted', <<~'E' );
    sub one ($n) { return [$n] }
    sub f ($n) { return one(10) if $n == 1; my $all = one(0); for my $i (1 .. $n) { for my $j (1 .. 2) { $all = [$all->[0] + $i] } } return $all }
    for my $n (0 .. 3) { my $k = f($n); say "$n: $k->[0]" }
    E
done_testing;
