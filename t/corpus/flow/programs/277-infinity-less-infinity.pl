# infinity less infinity
use v5.44;
my $big = 9 ** 9 ** 9;
#: $big  Inf
my $same = $big;
my $more = $big + 1;
#: $more  Inf
my $none = $big - $same;
#~ $none  Inf | NaN
