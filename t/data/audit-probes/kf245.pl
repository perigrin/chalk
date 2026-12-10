sub f { return ('ab', 'cd') } for my $e (do { f() }) { $e =~ s/./X/; print "[$e]" } print "\n";
