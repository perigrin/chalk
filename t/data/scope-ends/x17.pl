use v5.42; no warnings;
package G { sub new ($c, $n) { return bless { n => $n }, $c } sub n ($s) { return $s->{n} } sub DESTROY ($s) { print "-$s->{n} " } }
sub f ($x) { $x //= G->new(2); print "f ", $x->n, " " } f(undef); print "end\n";
