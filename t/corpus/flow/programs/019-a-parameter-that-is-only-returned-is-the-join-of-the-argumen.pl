# a parameter that is only returned is the join of the arguments
use v5.44;
sub f ($p) {
    #: $p  Int | ArrayRef
    return $p;
}
f(1);
f([]);
