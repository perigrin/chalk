use v5.42; no warnings;
package G { sub new ($c, $n) { return bless { n => $n }, $c } sub n ($s) { return $s->{n} } sub DESTROY ($s) { print "-$s->{n} " } }
my ($x, $y) = (G->new(1)); print "a "; ($x, $y) = (undef, $x); print "b ", $y->n, " "; ($x, $y) = (); print "end\n";
