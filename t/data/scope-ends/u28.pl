use v5.42; no warnings;
package G { sub new ($c, $n) { return bless { n => $n }, $c } sub n ($s) { return $s->{n} } sub DESTROY ($s) { print "-$s->{n} " } }
my ($x, $y) = (G->new(1)); ($x, $y) = (undef, $x); print $y->n, " end\n";
