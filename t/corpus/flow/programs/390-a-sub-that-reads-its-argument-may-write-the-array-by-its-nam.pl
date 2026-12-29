# a sub that reads its argument may write the array by its name
use v5.44;
our @a = (1);
sub f { my ($x) = @_; @a = ( [] ); return }
@a = (1);
f( $a[0] );
my ($got) = @a;
#~ $got  ArrayRef | Int | Undef
