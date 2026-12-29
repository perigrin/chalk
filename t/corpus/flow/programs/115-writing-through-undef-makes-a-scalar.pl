# writing through undef makes a scalar
use v5.44;
my $x;
$$x = 5;
#: $x  ScalarRef
