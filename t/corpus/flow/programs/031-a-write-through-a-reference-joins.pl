# a write through a reference joins
# runs: | 1
use v5.44;
my $x = 1;
if (@ARGV) { my $r = \$x; $$r = []; }
#: $x  Int | ArrayRef
