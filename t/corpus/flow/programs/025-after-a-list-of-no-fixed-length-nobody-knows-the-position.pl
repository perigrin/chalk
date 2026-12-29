# after a list of no fixed length nobody knows the position
# runs: | 1
use v5.44;
sub f { return @ARGV ? 1 : () }
my ($p, $q) = (f(), []);
#: $p  Int | ArrayRef
#: $q  ArrayRef | Undef
