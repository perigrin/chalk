use v5.42; no warnings; package G { sub new ($c, $n) { return bless { n => $n }, $c } sub n ($s) { return $s->{n} } sub DESTROY ($s) { print "-$s->{n} " } } sub id ($o) { return $o->n } 
for (my $g = G->new(1); $g->n < 3; $g = G->new($g->n + 1)) { print "b " } print "end\n";
