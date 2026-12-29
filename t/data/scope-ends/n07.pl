use v5.42; no warnings;
package G { sub new ($c, $n) { return bless { n => $n }, $c } sub n ($s) { return $s->{n} } sub DESTROY ($s) { print "-$s->{n} " } }
my ($x, $y, $z) = (G->new(1), G->new(2), G->new(3)); ($x, $y, $z) = ($z, $x, $y); print $x->n, " ", $y->n, " ", $z->n, "\n";
