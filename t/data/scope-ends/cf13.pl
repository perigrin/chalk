use v5.42; no warnings; package G { sub new ($c, $n) { return bless { n => $n }, $c } sub n ($s) { return $s->{n} } sub DESTROY ($s) { print "-$s->{n} " } } sub id ($o) { return $o->n } sub show ($x) { print "s$x "; return $x } 
for (id(G->new(9)), my $i = 0; $i < 2; $i++) { print "b " } print "end\n";
