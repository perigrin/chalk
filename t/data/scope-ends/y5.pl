use v5.42; no warnings;
package G { sub new ($c, $n) { return bless { n => $n }, $c } sub n ($s) { return $s->{n} } sub DESTROY ($s) { print "-$s->{n} " } }
my $c; for my $i (1..3) { my $g = G->new($i); $c = $i == 2 ? sub { $g->n } : sub { "x" . $g->n }; print $c->() } print "l "; undef $c; print "end\n";
