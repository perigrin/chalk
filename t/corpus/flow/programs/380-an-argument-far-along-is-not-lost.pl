# an argument far along is not lost
use v5.44;
sub fourth { return $_[3] }
my $x = fourth( 1, 2, 3, [] );
#~ $x  Int | ArrayRef | Undef
sub hands_on { return &fourth }
my $y = hands_on( 1, 2, 3, [] );
#~ $y  Int | ArrayRef | Undef
