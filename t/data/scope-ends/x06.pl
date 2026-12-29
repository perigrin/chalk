use v5.42; no warnings;
package G { sub new ($c, $n) { return bless { n => $n }, $c } sub n ($s) { return $s->{n} } sub DESTROY ($s) { print "-$s->{n} " } }
sub f { my @c; push @c, G->new(1); print "p "; @c = (); print "q " } f(); print "end\n";
