# an operator may give the variable itself
use v5.44;
my ($p, $q, $r, $s) = (1, 1, 1, 1);
$_ = [] for ($p || 2), do { $q }, ($r = 1), ++$s;
#~ $p  Int | ArrayRef
#~ $q  Int | ArrayRef
#~ $r  Int | ArrayRef
#~ $s  Int | Inf | ArrayRef
