use v5.42; no warnings; package G { sub new ($c, $n) { return bless { n => $n }, $c } sub n ($s) { return $s->{n} } sub DESTROY ($s) { print "-$s->{n} " } } sub id ($o) { return $o->n } 
sub f { return id(G->new(1)) } sub g { return f() + id(G->new(7)) } print g(), " end\n";
