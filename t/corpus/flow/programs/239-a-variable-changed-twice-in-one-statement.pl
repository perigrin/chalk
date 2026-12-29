# a variable changed twice in one statement
use v5.44;
my $i = 1;
$i = [ $i++ ];
#~ $i  ArrayRef | Int | Inf
