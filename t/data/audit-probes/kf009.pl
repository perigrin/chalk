sub f { return ('ab', 'cd') } for my $e (f()) { $e++; print "[$e]" } print "\n";
