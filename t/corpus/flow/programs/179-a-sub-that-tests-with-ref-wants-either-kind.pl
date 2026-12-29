# a sub that tests with `ref` wants either kind
use v5.44;
sub first_of ($x) {
    #: $x  Int | ArrayRef
    if (ref $x) { return $x->[0] }
    return $x + 1;
}
first_of([5]);
first_of(4);
