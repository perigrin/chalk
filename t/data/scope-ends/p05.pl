use v5.42; no warnings;
package G { sub new ($c, $n) { return bless { n => $n }, $c } sub n ($s) { return $s->{n} } sub DESTROY ($s) { print "-$s->{n} " } }
sub f { my ($x, $y) = @_; ($x, $y) = ($y, $x); print $x->n, $y->n, " " } f(G->new(1), G->new(2)); print "end\n";
