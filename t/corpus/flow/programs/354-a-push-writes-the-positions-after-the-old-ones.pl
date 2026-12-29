# a push writes the positions after the old ones
use v5.44;
my @a;
push @a, 5;
push @a, [];
#: $a[0]  Int
#: $a[1]  ArrayRef
#: $a[2]  Undef
