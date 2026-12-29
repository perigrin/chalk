# an lvalue sub gives the variable
# runs: | 1
use v5.44;
my ( $x, $y ) = ( 1, 1 );
sub pick :lvalue { $_[0] ? $x : $y }
pick( scalar @ARGV ) = [];
#: $x  Int | ArrayRef
#: $y  Int | ArrayRef
