# a default is an argument too
use v5.44;
sub f ($p = []) {
    #: $p  Int | ArrayRef
}
f(1);
f();
