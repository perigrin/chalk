# a list assignment may die between its writes
use v5.44;
my $x = 1;
for my $c (1) { eval { ($x, $c) = ([], 2) } }
#~ $x  Int | ArrayRef
