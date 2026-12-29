# use integer gives an Int of anything
# runs: 2.5 | inf
use v5.44;
my $n = $ARGV[0];
{
    use integer;
    my $sum = $n + 1;
    #: $sum  Int
    my $half = 5 / 2;
    #: $half  Int
}
my $sum = $n + 1;
#~ $sum  Num | Inf | NaN
