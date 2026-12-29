use v5.42; no warnings;
package G { sub new ($c, $n) { return bless { n => $n }, $c } sub n ($s) { return $s->{n} } sub DESTROY ($s) { print "-$s->{n} " } }
sub f ($x) { print $x->n, $x->n, " "; return } my $g = G->new(1); f($g); print "end\n";
