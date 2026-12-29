# tied and lock make the element
use v5.44;
my @a = (1);
my $is_tied = tied $a[1];
my ( $p, $q ) = ( @a, [] );
#: $q  Undef
my @b = (1);
lock $b[1];
my ( $r, $s ) = ( @b, [] );
#: $s  Undef
