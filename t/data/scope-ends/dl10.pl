use v5.42; no warnings; package G { sub new ($c, $n) { return bless { n => $n }, $c } sub n ($s) { return $s->{n} } sub DESTROY ($s) { print "-$s->{n} " } } 
our @keep; package X { sub DESTROY ($s) { print "X", scalar(@main::keep), " " } } @keep = (bless({}, "X"), 3); @keep = (); print "k@keep\n"; @keep = (3, bless({}, "X")); @keep = (1,2,3); print "k@keep\n";
