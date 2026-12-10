sub f { return ('ab', 'cd') } for my $e (f()) { local $/ = 'b'; chomp $e; print "[$e]" } print "\n";
