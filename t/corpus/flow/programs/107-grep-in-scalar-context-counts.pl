# grep in scalar context counts
use v5.44;
my $n = grep { 1 } [], [];
#: $n  Int
