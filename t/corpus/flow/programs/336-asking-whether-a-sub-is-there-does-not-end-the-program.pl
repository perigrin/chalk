# asking whether a sub is there does not end the program
use v5.44;
my $f;
my $n = 1;
if ( !defined &$f ) { $n = [] }    # certain: uninitialized
#: $f  Undef
#~ $n  ArrayRef | Int
