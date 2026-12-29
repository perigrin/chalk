# a list assignment in scalar context counts
use v5.44;
my $n = () = ('a', 'b');
#: $n  Int
