# a named parameter has what is given by its name
use v5.44;
no warnings 'experimental';
sub f ( $x, :$alpha, :$beta = 7 ) { return $alpha }
my $v = f( 1, beta => 'abc', alpha => [] );
#: $v  ArrayRef
sub g ( $x, :$alpha, :$beta = 7 ) { return $beta }
my $w = g( 1, alpha => [] );
#: $w  Int
