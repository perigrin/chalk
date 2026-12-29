use v5.42; no warnings;
package G { sub new ($c, $n) { return bless { n => $n }, $c } sub n ($s) { return $s->{n} } sub DESTROY ($s) { print "-$s->{n} " } }
my @l = map { G->new($_) } 1..3; my ($a, $b, $c) = @l; ($a, $b, $c) = ($c, $a, $b); print $a->n, $b->n, $c->n, "\n";
