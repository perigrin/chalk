sub f { return ('ab', 'cd') } for my $e (f()) { vec($e, 0, 8) = 81; print "[$e]"; } print "\n";
