# the arguments do not narrow a parameter that is only read as a number
use v5.44;
sub area ($w, $h) { return $w * $h }
my $n = area(2, 3);
#~ $n  Num | Inf | NaN
