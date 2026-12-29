# an early return does not reach what follows
# runs: | 1
use v5.44;
sub f {
    my $x = [];
    if (@ARGV) { $x = 1; return $x }
    #: $x  ArrayRef
    return 0;
}
f();
