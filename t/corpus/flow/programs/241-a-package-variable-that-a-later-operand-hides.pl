# a package variable that a later operand hides
use v5.44;
our $g = 1;
my ($seen) = ($g, local $g = []);
#~ $seen  Undef | Int | ArrayRef
