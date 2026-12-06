package D; sub new { bless {n => $_[1]}, $_[0] } sub DESTROY { print "D$_[0]{n};" } package main; eval { my $o = D->new(1); die "x\n" }; print "caught;after\n";
