# two variables from one call are not tied together
# runs: | 1
use v5.44;
sub f ($ok) { return $ok ? (1, 2) : (undef, undef) }
my ($p, $q) = f(scalar @ARGV);
if (defined $p) {
    #: $p  Int
}
#: $q  Int | Undef
