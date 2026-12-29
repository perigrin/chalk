use v5.42; no warnings; package G { sub new ($c, $n) { return bless { n => $n }, $c } sub n ($s) { return $s->{n} } sub DESTROY ($s) { print "-$s->{n} " } } 
our %h = (d => G->new(1)); delete local $h{d}; print "a ", scalar(keys %h), "\n"; END { print "E", scalar(keys %h), " " }
