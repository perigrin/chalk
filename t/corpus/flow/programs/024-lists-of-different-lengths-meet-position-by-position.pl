# lists of different lengths meet position by position
# runs: | 1
use v5.44;
sub f { return @ARGV ? (1, []) : ({}) }
my ($p, $q) = f();
#: $p  Int | HashRef
#: $q  ArrayRef | Undef
