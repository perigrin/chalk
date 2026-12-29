# a counter stays a count
use v5.44;
my $n = 0;
my $sum = 0;
my $all = 1;
for my $x (1, 2, 3) { $n++; $sum += $x; $all *= $x }
#~ $n    Int | Inf
#~ $sum  Int | Inf
#~ $all  Int | Inf | NaN
my $left = $sum - $n;
#~ $left  Int | Inf | NaN
