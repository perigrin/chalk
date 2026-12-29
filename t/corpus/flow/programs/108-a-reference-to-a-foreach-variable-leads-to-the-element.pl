# a reference to a foreach variable leads to the element
use v5.44;
my $x = 1;
my $r;
for my $e ($x) { $r = \$e }
$$r = [];
#~ $x  Int | ArrayRef
