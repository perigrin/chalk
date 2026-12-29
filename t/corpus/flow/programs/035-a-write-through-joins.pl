# a write through @_ joins
# runs: | 1
use v5.44;
my $x = 1;
if (@ARGV) { sub set { $_[0] = [] } set($x); }
#: $x  Int | ArrayRef
