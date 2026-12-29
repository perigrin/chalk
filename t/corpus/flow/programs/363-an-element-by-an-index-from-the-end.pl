# an element by an index from the end
use v5.44;
my @a = ( 1, 2 );
$a[-1] = [];
my ( $p, $q, $r ) = @a;
#~ $p  ArrayRef | Int | Undef
#~ $r  ArrayRef | Int | Undef
