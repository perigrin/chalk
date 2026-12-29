# an assignment gives the variable and not its value
use v5.44;
my $x = 1;
my ($p) = (++$x, $x = []);
#~ $p  Int | Inf | ArrayRef
