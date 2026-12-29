# a true list assignment proves a count, not a defined value
# runs: | 1
use v5.44;
sub f { return @ARGV ? (undef) : (1) }
if ((my ($x) = f())) {
    #: $x  Int | Undef
}
