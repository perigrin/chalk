use v5.42; no warnings;
package G { sub new ($c, $n) { return bless { n => $n }, $c } sub n ($s) { return $s->{n} } sub DESTROY ($s) { print "-$s->{n} " } }
my ($a, $b) = map { G->new($_) } 1..2; ($a, $b) = ($b, $a); print $a->n, $b->n, "\n";
