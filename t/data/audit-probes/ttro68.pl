package D; sub new { bless {n => $_[1]}, $_[0] } sub DESTROY { print "D$_[0]{n};" } package main; sub f { my $o = D->new(1); "ret;" } print f(), "after\n";
