# a list assignment reads before it writes
use v5.44;
my ($x, $y) = (1, []);
($x, $y) = ($y, $x);
#: $x  ArrayRef
#: $y  Int
