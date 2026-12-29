# undef on every path is certain
use v5.44;
my $x;
my $y = $x + 1;    # certain: Use of uninitialized value $x in addition
