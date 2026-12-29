# a parameter that another sub writes first is not used before
use v5.44;
sub init ($r) { $$r = 5 }
sub f ($x) { init(\$x); return $x + 1 }
my $got = f([]);
#~ $got  Int | Inf
