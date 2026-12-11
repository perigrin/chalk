our $e; sub g { $e .= '!' } sub f { return ('ab', 'cd') } for $e (f()) { g(); print "[$e]" } print "\n";
