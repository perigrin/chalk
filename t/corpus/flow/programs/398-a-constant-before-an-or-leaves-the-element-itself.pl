# a constant before an or leaves the element itself
use v5.44;
use constant DEBUG => 0;
my @a = (1);
for ( DEBUG || $a[1] ) { }
my ( $p, $q ) = ( @a, [] );
#~ $q  ArrayRef | Undef
