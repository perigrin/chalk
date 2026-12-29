# reading an array gives its positions and leaves them alone
use v5.44;
sub f { return ( 1, undef ) }
my @y = f();
my ( $p, $q ) = @y;
#: $p  Int
#: $q  Undef
sub second { my ( $one, $two ) = @_; return $two }
my $two = second( 'abc', @y );
#: $two  Int
#: $y[0]  Int
#: $y[1]  Undef
