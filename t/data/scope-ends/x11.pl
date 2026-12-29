use v5.42; no warnings;
package G { sub new ($c, $n) { return bless { n => $n }, $c } sub n ($s) { return $s->{n} } sub DESTROY ($s) { print "-$s->{n} " } }
my @c; push @c, G->new(1); my $x = $c[0]->n; print "x$x "; @c = map { G->new($_) } 5..6; print "q "; print scalar(@c), " "; @c = (); print "end\n";
