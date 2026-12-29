# a write by index to an array that is read as a list
use v5.44;
my @a = ( 1, 2 );
$a[1] = [];
$a[3] = 'abc';
my ( $p, $q, $hole, $s ) = @a;
#: $p  Int
#: $q  ArrayRef
#: $hole  Undef
#: $s  Str
