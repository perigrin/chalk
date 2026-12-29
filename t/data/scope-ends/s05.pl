use v5.42; no warnings;
package G { sub n ($s) { $s->[0] } } my ($x, $y) = (bless([1], "G"), bless([2], "G")); ($x, $y) = ($y, $x); my $r = $x->n; print "$r\n";
