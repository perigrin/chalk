use v5.42; no warnings; package G { sub new ($c, $n) { return bless { n => $n }, $c } sub n ($s) { return $s->{n} } sub DESTROY ($s) { print "-$s->{n} " } } 
our @keep; package X { sub DESTROY ($s) { print "X "; push @main::keep, 7 } } @keep = (bless {}, "X"); @keep = (1, 2); print "k@keep\n";
