use v5.42; no warnings;
package G { sub new ($c, $n) { return bless { n => $n }, $c } sub n ($s) { return $s->{n} } sub DESTROY ($s) { print "-$s->{n} " } }
my @c; push @c, G->new(1), G->new(2); shift @c; print "m "; @c = (); print "end\n";
