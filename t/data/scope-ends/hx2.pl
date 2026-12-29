use v5.42; no warnings; package G { sub new ($c, $n) { return bless { n => $n }, $c } sub n ($s) { return $s->{n} } sub DESTROY ($s) { print "-$s->{n} " } } sub id ($o) { return $o->n } 
sub f { return id(G->new(1)) + id(G->new(2)) } sub g { my $x = 1; return f() } print g(), " end\n";
