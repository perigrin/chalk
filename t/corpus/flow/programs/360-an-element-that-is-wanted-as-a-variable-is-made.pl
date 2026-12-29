# an element that is wanted as a variable is made
use v5.44;
my @a = ('k');
for ( $a[1] ) { }
my ( $p, $q, $r ) = ( @a, [] );
#: $p  Str
#: $q  Undef
#: $r  ArrayRef
my @b = (1);
my $to = \$b[2];
my ( $x, $y, $z, $end ) = ( @b, [] );
#: $y  Undef
#: $z  Undef
#: $end  ArrayRef
