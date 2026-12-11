sub f { return ('ab', 'cd') } for my $e (f()) { print lc($e), uc $e; $e .= '!'; print "[$e]" } print "\n";
