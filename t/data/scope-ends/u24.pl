use v5.42; no warnings;
package G { sub new ($c, $n) { return bless { n => $n }, $c } sub n ($s) { return $s->{n} } sub DESTROY ($s) { print "-$s->{n} " } }
sub f ($o) { return 1 } sub g { return f(G->new(1)) + f(G->new(2)) } print g(), " end\n";
