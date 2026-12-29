# asking a scalar through undef makes it
use v5.44;
my ( $x, $n ) = ( undef, 1 );
eval { my $d = defined $$x; $n = []; 1 };
#: $x  ScalarRef
#: $n  ArrayRef
sub take { return }
my $y;
take($$y);
#: $y  ScalarRef
