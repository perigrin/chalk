# a default in the next sub still sees an undef
use v5.44;
sub half { my $n = shift // 2.5; return $n * 2 }
sub outer { my ($k) = @_; return half($k) }
my $got = outer(undef);
#~ $got  Num | Inf | NaN
