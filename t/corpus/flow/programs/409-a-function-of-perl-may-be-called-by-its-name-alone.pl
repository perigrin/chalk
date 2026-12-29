# a function of perl may be called by its name alone
use v5.44;
my $n = wait;
#: $n  Int
my $next = $n + 1;
#~ $next  Int | Inf
my $line = __LINE__;
#: $line  Int
