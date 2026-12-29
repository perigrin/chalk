# asking whether a sub is there proves nothing
use v5.44;
my $f;
my $is = defined &$f;    # certain: uninitialized
#: $f  Undef
#~ $is  True | False
