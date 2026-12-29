# a goto forward passes what it jumps over
# runs: | 1
use v5.44;
my $x = 1;
goto DONE if @ARGV;
$x = [];
DONE:
#: $x  Int | ArrayRef
