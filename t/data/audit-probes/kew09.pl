sub f { return ('ab', 'cd') } for my $e (f()) { substr($e, 0, 1) = 'Q'; print "[$e]" } print "\n";
