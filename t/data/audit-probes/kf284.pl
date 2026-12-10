sub f { return ('ab', 'cd') } for our $e (f()) { $e .= '!'; print "[$e]" } print "\n";
