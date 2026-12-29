# text compared as a number
# runs: ann | 5
use v5.44;
my $p = $ARGV[0];
my $same = $p == 5;    # possible: isn't numeric
