# counting up from undef gives a number
use v5.44;
my $n;
my $old = $n++;
#: $old  Int
#~ $n  Int | Inf
