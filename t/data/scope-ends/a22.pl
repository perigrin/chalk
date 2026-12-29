use v5.42; no warnings;
package G { sub new ($c, $n) { return bless { n => $n }, $c } sub n ($s) { return $s->{n} } sub DESTROY ($s) { print "-$s->{n} " } }
my ($a, $b, $c) = map { G->new($_) } 1..3; ($a, $b, $c) = ($c, $a, $b); print $a->n, $b->n, $c->n, " "; ($a, $b) = ($b); print "m "; $c = $a; print "end1 "; undef $a; undef $c; print "end\n";
