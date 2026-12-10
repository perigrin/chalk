sub f { return ("ab\n", "cd\n") } for my $e (f()) { my $c = chomp $e; print "[$c$e]" } print "\n";
