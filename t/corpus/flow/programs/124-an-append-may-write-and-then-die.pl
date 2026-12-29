# an append may write and then die
use v5.44;
my ($x, $u) = ([]);
eval { use warnings FATAL => 'all'; $x .= $u };
#~ $x  ArrayRef | Str
