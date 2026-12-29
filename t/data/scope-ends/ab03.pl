use v5.42; no warnings;
package G { sub new ($c, $n) { return bless { n => $n }, $c } sub n ($s) { return $s->{n} } sub DESTROY ($s) { print "-$s->{n} " } }
my %h = (d => G->new(1)); print "a "; delete local $h{d}; print "b "; print exists $h{d} ? 1 : 0, "\n";
