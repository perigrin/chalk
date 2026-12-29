use v5.42; no warnings; package G { sub new ($c, $n) { return bless { n => $n }, $c } sub n ($s) { return $s->{n} } sub DESTROY ($s) { print "-$s->{n} " } } sub id ($o) { return $o->n } sub show ($x) { print "s$x "; return $x } 
my $k = G->new(1); for ($k = G->new(2); $k->n < 4; $k = G->new($k->n + 1)) { print "b " } print "end\n";
