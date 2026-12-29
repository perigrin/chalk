# local gives the old value back however the scope is left
use v5.44;
our $g = 1;
eval {
    local $g = [];
    #: $g  ArrayRef
    die "out\n";
};
#~ $g  Int | ArrayRef
