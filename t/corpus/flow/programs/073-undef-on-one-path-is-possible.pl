# undef on one path is possible
# runs: | 1
use v5.44;
my $x;
$x = 1 if @ARGV;
my $y = $x + 1;    # possible: Use of uninitialized value $x in addition
