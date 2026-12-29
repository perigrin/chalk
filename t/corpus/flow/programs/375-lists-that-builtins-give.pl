# lists that builtins give
use v5.44;
my @a = ( 1, [], 'abc' );
my ( $s0, $s1 ) = @a[ 1, 0 ];
#: $s0  ArrayRef
#: $s1  Int
my $one = ( 7, [], 9 )[1];
#: $one  ArrayRef
my @e = ()[0];
my ( $none, $r ) = ( @e, [] );
#: $none  ArrayRef
my ( $x0, $x1, $x2 ) = ( 1, [] ) x 2;
#: $x1  ArrayRef
#: $x2  Int
my ($from) = 1 .. 3;
#~ $from  Int | Undef
