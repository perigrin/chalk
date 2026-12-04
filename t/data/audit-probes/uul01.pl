package K; sub new { bless {}, shift } sub DESTROY { print "d;" } package main; { my $o = K->new; } print "after\n";
