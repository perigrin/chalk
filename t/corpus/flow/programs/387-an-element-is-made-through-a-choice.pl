# an element is made through a choice
use v5.44;
my $t = 1;
my @a = (1);
for ( $t ? $a[2] : 0 ) { }
my ( $p, $q ) = ( @a, [] );
#~ $q  ArrayRef | Undef
my @b = (1);
for ( !$t || $b[2] ) { }
my ( $r, $s ) = ( @b, [] );
#~ $s  ArrayRef | Undef
my @c = (1);
for ( do { $c[2] } ) { }
my ( $u, $v ) = ( @c, [] );
#~ $v  ArrayRef | Undef
