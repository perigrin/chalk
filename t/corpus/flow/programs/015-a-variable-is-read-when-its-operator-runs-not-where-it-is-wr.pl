# a variable is read when its operator runs, not where it is written
use v5.44;
my $x = 1;
my ($first) = ($x, $x = []);
#: $first  ArrayRef
