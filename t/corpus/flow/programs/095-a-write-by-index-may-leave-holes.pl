# a write by index may leave holes
use v5.44;
my @a;
$a[1] = 1;
my ($first, $second) = @a;
#: $first  Undef
#: $second  Int
