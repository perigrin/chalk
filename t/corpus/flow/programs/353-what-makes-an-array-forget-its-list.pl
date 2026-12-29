# what makes an array forget its list
use v5.44;
my @a = ( 1, [] );
$#a = 0;
$#a = 1;
my ( $p, $q ) = @a;
#~ $q  Int | ArrayRef | Undef
our @g = ( 1, [] );
{ local @g = ('abc'); }
my ($back) = @g;
#~ $back  ArrayRef | Str | Undef
