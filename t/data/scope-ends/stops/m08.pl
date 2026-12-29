use v5.42; no warnings;
package G { sub new ($c, $n) { return bless { n => $n }, $c } sub n ($s) { return $s->{n} } sub DESTROY ($s) { print "-$s->{n} " } }
sub f { my $h = G->new(2); g2() } sub g2 { my $k = G->new(3); exit 3 } END { print "END\n" } f();
