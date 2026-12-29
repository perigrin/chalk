use v5.42; no warnings;
package G { sub new ($c, $n) { return bless { n => $n }, $c } sub n ($s) { return $s->{n} } sub DESTROY ($s) { print "-$s->{n} " } }
sub f { my $x = shift; print $x->n, $x->n, "\n" } my $o = G->new(1); f($o); f($o);
