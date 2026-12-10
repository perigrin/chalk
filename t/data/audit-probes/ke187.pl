sub f { return ("ab\n") } for my $e (f()) { chomp $e; print "[$e]\n" }
