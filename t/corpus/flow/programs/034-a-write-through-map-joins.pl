# a write through map joins
# runs: | 1
use v5.44;
my $x = 1;
if (@ARGV) { my @l = map { $_ = [] } $x; }
#: $x  Int | ArrayRef
