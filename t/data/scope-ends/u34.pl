use v5.42; no warnings;
package G { sub new ($c, $n) { return bless { n => $n }, $c } sub n ($s) { return $s->{n} } sub DESTROY ($s) { print "-$s->{n} " } }
sub f ($x, $y) { my $t = $x; $x = $y; $y = $t; print $x->n, $y->n, " " } f(G->new(1), G->new(2)); print "end\n";
