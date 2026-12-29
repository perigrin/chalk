# positions start after the scalars of a list assignment
use v5.44;
my ( $first, @rest ) = ( 1, [], 2 );
#: $rest[0]  ArrayRef
#: $rest[1]  Int
$rest[1] = 'abc';
#: $rest[0]  ArrayRef
