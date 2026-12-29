# an argument that the sub cannot use is an error at the call
use v5.44;
sub addone { my ($m) = @_; return $m + 1 }
#! []  Num
my $sum = addone([]);
#~ $sum  Num | Inf | NaN
