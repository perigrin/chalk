# a loop may run no turn
# runs: | 1
use v5.44;
my $x;
for my $n (@ARGV) { $x = $n }
#: $x  Undef | Str
