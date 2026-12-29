# grep gives the variables themselves
# runs: | 1
use v5.44;
my $x = 1;
if (@ARGV) { $_ = [] for grep { 1 } $x }
#: $x  Int | ArrayRef
