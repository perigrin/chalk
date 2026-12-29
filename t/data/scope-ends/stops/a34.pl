use v5.42; no warnings;
package G { sub new ($c, $n) { return bless { n => $n }, $c } sub n ($s) { return $s->{n} } sub DESTROY ($s) { print "-$s->{n} " } }
my $g = G->new(1); END { print "END\n" } sub f { my $h = G->new(2); g2(); print "no" } sub g2 { my $k = G->new(3); undef $g; exit 3 } f();
