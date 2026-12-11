sub f { return ('ab', 'cd') } for my $e (f()) { printf STDOUT "<%s>", $e; $e .= '!'; print "[$e]" } print "\n";
