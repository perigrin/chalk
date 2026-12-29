use v5.42; no warnings; package G { sub new ($c, $n) { return bless { n => $n }, $c } sub n ($s) { return $s->{n} } sub DESTROY ($s) { print "-$s->{n} " } } sub id ($o) { return $o->n } sub show ($x) { print "s$x "; return $x } 
for (my $g = G->new(1); $g->n < 5; $g = G->new($g->n + 1)) { next if $g->n == 2; last if $g->n == 4; print "b " } print "end\n";
