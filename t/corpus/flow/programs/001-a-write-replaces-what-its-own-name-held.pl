# a write replaces what its own name held
use v5.44;
my $x = 1;
#: $x  Int
$x = [];
#: $x  ArrayRef
