# the end of a local element
use v5.44;
our @g = (1);
{ local $g[2] = 5; }
my ( $p, $q ) = ( @g, [] );
#~ $q  ArrayRef | Int | Undef
