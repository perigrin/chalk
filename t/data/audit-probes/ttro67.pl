package D; sub new { bless {n => $_[1]}, $_[0] } sub DESTROY { print "D$_[0]{n};" } package main; my $o = D->new(1); $o = D->new(2); print "mid;"; $o = undef; print "after\n";
