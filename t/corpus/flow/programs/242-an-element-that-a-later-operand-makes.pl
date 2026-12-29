# an element that a later operand makes
use v5.44;
my %h;
my ($seen) = ($h{a}, $h{a} = 5);
#~ $seen  Undef | Int
