# map gives copies
use v5.44;
my $x = 1;
$_ = [] for map { $x } 1;
#: $x  Int
