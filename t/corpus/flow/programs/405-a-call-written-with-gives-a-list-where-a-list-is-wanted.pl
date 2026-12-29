# a call written with & gives a list where a list is wanted
use v5.44;
sub f { return ( 1, [] ) }
my ( $x, $y ) = &f();
#: $x  Int
#: $y  ArrayRef
my $code = \&f;
my ( $p, $q ) = &$code();
#: $p  Int
#: $q  ArrayRef
my ( $r, $s ) = &{$code}();
#: $r  Int
#: $s  ArrayRef
my $last = &f();
#: $last  ArrayRef
