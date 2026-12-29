# a sorted list has the types of what was sorted
use v5.44;
my @l = ( 3, 1 );
my ($x) = sort { $a <=> $b } @l;
#: $x  Int
my ($y) = reverse 1, 2;
#: $y  Int
