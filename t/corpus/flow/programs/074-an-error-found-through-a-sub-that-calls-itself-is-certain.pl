# an error found through a sub that calls itself is certain
use v5.44;
sub depth ($n) { return $n <= 0 ? 0 : depth($n - 1) }
bless depth(3), 'Foo';    # certain: Can't bless non-reference value
