package D; sub new { bless {n => $_[1]}, $_[0] } sub DESTROY { print "D$_[0]{n};" } package main; for my $i (1 .. 2) { my $o = D->new($i); print "loop$i;" } print "after\n";
