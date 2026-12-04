package K; sub new { bless {n => $_[1]}, $_[0] } sub DESTROY { print "d$_[0]{n};" } package main; my $o = K->new(1); $o = K->new(2); undef $o; print "end\n";
