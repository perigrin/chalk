use v5.42; no warnings;
package G { sub new ($c, $n) { return bless { n => $n }, $c } sub n ($s) { return $s->{n} } sub DESTROY ($s) { print "-$s->{n} " } }
sub f ($x) { print $x->n, "a", 5, " ", $x->{n}, " "; print "v" . $x->n, "w" . $x->n, " "; return } f(G->new(1)); print "end\n";
