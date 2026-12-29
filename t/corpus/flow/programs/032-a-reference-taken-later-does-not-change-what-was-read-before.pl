# a reference taken later does not change what was read before it
use v5.44;
my $x = 1;
my $before = $x;
my $r = \$x;
$$r = [];
#: $before  Int
