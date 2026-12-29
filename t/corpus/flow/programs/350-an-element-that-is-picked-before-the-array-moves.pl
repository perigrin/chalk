# an element that is picked before the array moves
use v5.44;
my @a = (1);
my ( $before, $gone ) = ( $a[0], shift @a );
#~ $before  Int | Undef
my @b = ( undef, 5, [] );
my $old = \$b[0];               # or perl warns that the element written below is gone
$b[0] //= shift @b;
#~ $b[0]  Int | Undef
#~ $b[1]  ArrayRef | Undef
