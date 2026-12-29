# a write by a closure joins
# runs: | 1
use v5.44;
my $x = 1;
if (@ARGV) { my $f = sub { $x = [] }; $f->(); }
#: $x  Int | ArrayRef
