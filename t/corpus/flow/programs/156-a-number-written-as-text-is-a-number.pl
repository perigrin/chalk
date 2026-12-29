# a number written as text is a number
use v5.44;
my $n = '3';
#: $n  Int
my $sum = $n + '4';
#~ $sum  Int | Inf
