use v5.42; no warnings;
package G { sub new ($c, $n) { bless [$n], $c } sub n ($s) { $s->[0] } } my ($x, $y) = (G->new(1), G->new(2)); ($x, $y) = ($y, $x); print $x->n, $y->n, "\n";
