use v5.42; no warnings; package G { sub new ($c, $n) { return bless { n => $n }, $c } sub n ($s) { return $s->{n} } sub DESTROY ($s) { print "-$s->{n} " } } sub id ($o) { return $o->n } sub show ($x) { print "s$x "; return $x } 
sub f { for (my $i = id(G->new(9)); $i < 11; $i++) { print "b " } print "z "; return 1 } f(); print "end\n";
