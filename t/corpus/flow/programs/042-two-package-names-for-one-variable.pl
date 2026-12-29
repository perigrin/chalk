# two package names for one variable
use v5.44;
our ($x, $y);
*x = \$y;
$x = 1;
$y = [];
my $got = $x;
#~ $got  Int | ArrayRef
