# last with a label leaves the outer loop
# runs: | 1
use v5.44;
my $x = 1;
OUTER: while (1) {
    for my $turn ( 1, 2 ) { $x = []; last OUTER if @ARGV }
    $x = 'a';
    last;
}
#: $x  Str | ArrayRef
