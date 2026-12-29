# a sort that only compares makes no element
use v5.44;
my @a = (1);
{ no warnings 'uninitialized'; my @t = sort { $b <=> $a } $a[2], 3 }
my ( $p, $q ) = ( @a, [] );
#: $p  Int
#~ $q  ArrayRef | Undef
