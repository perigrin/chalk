use v5.42; no warnings; package G { sub new ($c, $n) { return bless { n => $n }, $c } sub n ($s) { return $s->{n} } sub DESTROY ($s) { print "-$s->{n} " } } sub id ($o) { return $o->n } 
sub f { return id(G->new(1)) + id(G->new(2)) } sub g ($o) { return f() + 1 } sub h { return g(G->new(5)) + 1 } print h(), " end\n";
