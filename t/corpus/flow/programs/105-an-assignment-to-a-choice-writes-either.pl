# an assignment to a choice writes either
# runs: | 1
use v5.44;
my ($p, $q) = (1, 1);
(@ARGV ? $p : $q) = [];
#: $p  Int | ArrayRef
#: $q  Int | ArrayRef
