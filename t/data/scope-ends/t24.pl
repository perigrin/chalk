use v5.42; no warnings;
package G { sub new ($c, $n) { return bless { n => $n }, $c } sub n ($s) { return $s->{n} } sub DESTROY ($s) { print "-$s->{n} " } }
for (my $g = G->new(1); $g && $g->n < 4; $g = G->new($g->n + 1)) { print "b", $g->n, " " } print "end\n";
