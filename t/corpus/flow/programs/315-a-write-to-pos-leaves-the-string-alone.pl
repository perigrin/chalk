# a write to pos leaves the string alone
use v5.44;
my $n = 123;
pos($n) = 1;
#: $n  Int
