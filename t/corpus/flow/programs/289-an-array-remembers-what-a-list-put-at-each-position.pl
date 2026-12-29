# an array remembers what a list put at each position
use v5.44;
sub f { return ( 1, undef ) }
my @y = f();
#: $y[0]  Int
#: $y[1]  Undef
#: $y[2]  Undef
unshift @y, 'abc';
#: $y[0]  Str
#: $y[1]  Int
