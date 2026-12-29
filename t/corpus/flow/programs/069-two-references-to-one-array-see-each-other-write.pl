# two references to one array see each other write
# runs: | 1
use v5.44;
my $r = [1];
my $q = $r;
if (@ARGV) { $q->[0] = {} }
my $e = $r->[0];
#: $e  Int | HashRef
