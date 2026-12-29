use v5.42; no warnings;
package G { sub new ($c, $n) { return bless { n => $n }, $c } sub n ($s) { return $s->{n} } sub DESTROY ($s) { print "-$s->{n} " } }
use feature 'class'; class P { method set ($x) { $x = G->new(2); print "f "; return } } P->new->set(1); print "end\n";
