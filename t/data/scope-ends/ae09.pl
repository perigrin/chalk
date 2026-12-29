use v5.42; no warnings;
package G { sub new ($c, $n) { return bless { n => $n }, $c } sub n ($s) { return $s->{n} } sub DESTROY ($s) { print "-$s->{n} " } }
sub f ($x) { print $x->n, mk(3), " "; return } sub mk { return 4 } f(G->new(1)); print "end\n";
