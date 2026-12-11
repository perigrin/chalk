our $e = 'o'; sub g { local $e = 'z'; print "<$e>" } my @a = ('ab', 'cd'); for $e (@a) { g(); $e .= '!'; print "[$e]" } print "[@a][$e]\n";
