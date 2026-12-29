# redo does not run the test
# runs: | 1
use v5.44;
my ($x, $n) = (1, 0);
while (defined $x) {
    #: $x  Int | Undef
    if (!$n++ && @ARGV) { undef $x; redo }
    last;
}
