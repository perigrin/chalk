use v5.42; no warnings;
package G { sub new ($c, $n) { return bless { n => $n }, $c } sub n ($s) { return $s->{n} } sub DESTROY ($s) { print "-$s->{n} " } }
sub f ($x) { print "a", $x->n, " " , $x->n + 1, " " } f(G->new(1)); print "end\n";
