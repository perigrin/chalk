use v5.42; no warnings;
package G { sub new ($c, $n) { return bless { n => $n }, $c } sub n ($s) { return $s->{n} } sub DESTROY ($s) { print "-$s->{n} " } }
my @c = map { my $g = G->new($_); sub { $g->n } } 1..3; print "l "; shift @c; print "m "; shift @c; print "o "; shift @c; print "end\n";
