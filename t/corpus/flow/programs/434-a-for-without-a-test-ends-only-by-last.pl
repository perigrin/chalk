# a for (;;) without a test ends only by last
use v5.44;
my $x = 1;
for ( ;; ) { $x = []; last }
#: $x  ArrayRef
