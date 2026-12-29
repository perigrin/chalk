use v5.42; no warnings;
package G { sub new ($c, $n) { return bless { n => $n }, $c } sub n ($s) { return $s->{n} } sub DESTROY ($s) { print "-$s->{n} " } }
my @c; for my $i (1..2) { my $g = G->new($i); push @c, sub { $g = shift } } print "l "; $c[1]->(G->new(7)); print "m "; @c = (); print "end\n";
