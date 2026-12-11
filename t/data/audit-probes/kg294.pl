our $e; sub g { $e .= '!' } my @a = ('ab', 'cd'); for $e (@a) { g(); print "[$e]" } print "[@a]\n";
