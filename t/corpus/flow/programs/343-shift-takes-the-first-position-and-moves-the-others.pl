# shift takes the first position and moves the others
use v5.44;
sub f { return ( 1, undef ) }
my @y = f();
my $first = shift @y;
#: $first  Int
#: $y[0]  Undef
my $r = [];
@$r = ( 'abc', [] );
my $mine = shift @$r;
#: $mine  Str
#: $r->[0]  ArrayRef
