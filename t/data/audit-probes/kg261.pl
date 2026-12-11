sub f { return ('ab', 'cd') } for my $e (f()) { s/^/X/ for $e; print "[$e]"; } print "\n";
