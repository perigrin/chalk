# a goto back meets what comes before its label
use v5.44;
my ( $n, $x ) = ( 0, 1 );
AGAIN:
#: $x  Int | ArrayRef
if ( $n++ < 1 ) { $x = []; goto AGAIN }
#~ $x  Int | ArrayRef
