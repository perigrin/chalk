# a list after an or may make its elements
use v5.44;
my $f = @ARGV;
my @a = (1);
for ( $f || ( 0, $a[2] ) ) { }
my ( $p, $q ) = ( @a, [] );
#~ $q  ArrayRef | Undef
my @b = (1);
for ( !$f && ( $f ? 0 : $b[2] ) ) { }
my ( $r, $s ) = ( @b, [] );
#~ $s  ArrayRef | Undef
