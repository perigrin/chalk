# a constant found while the program is compiled
# runs: | 1
use v5.44;
use constant MANY => scalar @ARGV;
my $x = 1;
if (MANY) { $x = [] }
#: $x  Int | ArrayRef
