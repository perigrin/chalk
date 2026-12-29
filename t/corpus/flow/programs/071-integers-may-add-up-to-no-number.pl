# integers may add up to no number
# runs: | 1
use v5.44;
my $big = @ARGV ? 2 : 1e308;
my $sum = $big + $big;
#: $big  Int
#: $sum  Int | Inf
