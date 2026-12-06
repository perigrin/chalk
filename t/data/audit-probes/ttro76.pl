package D; sub new { bless {n => $_[1]}, $_[0] } sub DESTROY { print "D$_[0]{n};" } package main; my $c = do { my $o = D->new(1); sub { $o->{n} } }; print $c->(), ";"; undef $c; print "after\n";
