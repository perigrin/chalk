# unary plus gives the variable itself
use v5.44;
my $x = 1;
$_ = [] for +$x;
#~ $x  Int | ArrayRef
