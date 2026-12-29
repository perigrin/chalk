# a sub that calls itself is typed by its other arms
use v5.44;
sub depth ($n) { return $n <= 0 ? 0 : depth($n - 1) }
my $d = depth(3);
#: $d  Int
