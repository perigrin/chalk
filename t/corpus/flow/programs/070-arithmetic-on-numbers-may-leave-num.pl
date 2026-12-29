# arithmetic on numbers may leave Num
# runs: | 1e308 | NaN
use v5.44;
my $n = $ARGV[0] // 2;
my $product = $n * $n;
#: $product  Num | Inf | NaN
