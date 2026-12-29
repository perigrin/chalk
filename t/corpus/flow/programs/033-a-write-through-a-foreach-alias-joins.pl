# a write through a foreach alias joins
# runs: | 1
use v5.44;
my $x = 1;
if (@ARGV) { for my $e ($x) { $e = [] } }
#: $x  Int | ArrayRef
