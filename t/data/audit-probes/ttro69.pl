package D; sub new { bless {n => $_[1]}, $_[0] } sub DESTROY { print "D$_[0]{n};" } package main; my @l = map { D->new($_) } 1 .. 3; shift @l; print "mid;"; @l = (); print "after\n";
