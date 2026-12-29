# subs that call each other and want different things
use v5.44;
sub f ($x, $d) { return 0 unless $d; g($x, $d - 1); return $x + 1 }
sub g ($y, $d) { return 0 unless $d; f($y, $d - 1); return scalar @$y }
my $got = g([1], 1);
#: $got  Int
