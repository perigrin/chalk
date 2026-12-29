use v5.42; no warnings;
package Q { sub n { return 7 } sub DESTROY ($s) { print "Q " } } sub f { my $o = bless [], "Q"; print $o->n, $o->n, " " } f(); print "end\n";
