our $e; sub g { $e .= '!' } my @a = ('ab'); my @b = ('cd'); for $e (@a, @b) { g(); print "[$e]" } print "[@a @b]\n";
