# an index is a whole number
use v5.44;
my @a = ( 1, 2 );
$a[1.5] = [];
#: $a[1]  ArrayRef
#: $a[0]  Int
