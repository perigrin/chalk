use v5.42; no warnings;
package G { sub new ($c, $n) { return bless { n => $n }, $c } sub n ($s) { return $s->{n} } sub DESTROY ($s) { print "-$s->{n} " } }
sub f { for my $x (@_) { print $x->n, "=", $x->n, " " } } f(G->new(1), G->new(2)); print "end\n";
