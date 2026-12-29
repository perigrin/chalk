use v5.42; no warnings;
package G { sub new ($c, $n) { return bless { n => $n }, $c } sub n ($s) { return $s->{n} } sub DESTROY ($s) { print "-$s->{n} " } }
my @c; for my $i (1..3) { my $g = G->new($i); my $h = G->new(10 + $i); push @c, sub { $g->n . $h->n }, sub { $h->n } } print "l "; shift @c; print "m "; shift @c; print "o "; @c = (); print "end\n";
