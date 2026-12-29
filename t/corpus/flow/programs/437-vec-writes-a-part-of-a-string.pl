# vec writes a part of a string
use v5.44;
my $bits = '';
vec( $bits, 0, 8 ) = 65;
#: $bits  Str
my $n = vec( $bits, 0, 8 );
#: $n  Int
