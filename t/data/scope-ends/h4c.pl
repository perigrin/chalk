use v5.42; no warnings;
package G { sub new ($c, $n) { return bless { n => $n }, $c } sub n ($s) { return $s->{n} } sub DESTROY ($s) { print "-$s->{n} " } }
my ($x, @r) = (1, G->new(1), G->new(2)); print "p "; @r = (); print "end\n";
