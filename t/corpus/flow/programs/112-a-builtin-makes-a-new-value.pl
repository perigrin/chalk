# a builtin makes a new value
use v5.44;
my $x = [1];
for my $kind (ref $x) {
    #: $kind  Str
}
#: $x  ArrayRef
