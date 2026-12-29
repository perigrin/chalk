use v5.42; no warnings;
package G { sub new ($c, $n) { return bless { n => $n }, $c } sub n ($s) { return $s->{n} } sub DESTROY ($s) { print "-$s->{n} " } }
sub f ($x, $y = 4) { $x //= G->new(2); $y = G->new(5); print $x->n, " "; $x = 7; print "x7 " } f(undef); print "end\n";
