sub f { return ('ab', 'cd') } for my $e (f()) { chop $e; print "[$e]" } print "\n";
