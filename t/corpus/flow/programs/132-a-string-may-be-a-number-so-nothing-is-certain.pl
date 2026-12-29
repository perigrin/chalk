# a string may be a number, so nothing is certain
# runs: 5 | a
use v5.44;
my $x = $ARGV[0];
my $y = $x + 1;    # possible: isn't numeric
