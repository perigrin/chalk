package K; sub new { bless {}, shift } sub DESTROY { print "d;" } package main; sub f { my $o = K->new; 1 } f(); print "after\n";
