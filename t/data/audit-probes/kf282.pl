our $e; sub f { return ('ab', 'cd') } for $e (f()) { $e =~ s/./X/; print "[$e]" } print "\n";
