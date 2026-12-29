use v5.42; no warnings;
package G { sub n ($s) { $s->[0] } sub DESTROY ($s) { print "-$s->[0] " } } sub f ($x) { print $x->n, "-", $x->n, " " } f(bless [1], "G"); print "end\n";
