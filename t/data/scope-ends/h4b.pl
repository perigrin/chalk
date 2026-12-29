use v5.42; no warnings;
package G { sub new ($c, $n) { return bless { n => $n }, $c } sub n ($s) { return $s->{n} } sub DESTROY ($s) { print "-$s->{n} " } }
my @c; push @c, G->new(1), G->new(2); print "p "; @c = (2); print "q "; push @c, G->new(3); undef @c; print "end\n";
