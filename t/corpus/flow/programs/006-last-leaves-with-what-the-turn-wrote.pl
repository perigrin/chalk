# last leaves with what the turn wrote
# runs: | 1
use v5.44;
my $x = 1;
while (1) {
    if (@ARGV) { $x = {}; last }
    $x = [];
    last;
}
#: $x  HashRef | ArrayRef
