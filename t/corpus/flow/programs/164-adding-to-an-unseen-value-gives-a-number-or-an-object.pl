# adding to an unseen value gives a number or an object
# runs: int | object
use v5.44;
use Unseen;
my $n = Unseen::value();
my $sum = $n + 1;
#~ $sum  Num | Inf | NaN | Blessed[Ref]
