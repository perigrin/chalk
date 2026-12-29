# an element written after its array was read
use v5.44;
my @v = ( 1, 2 );
my ($first) = ( @v, $v[0] = [] );
#~ $first  Int | ArrayRef | Undef
