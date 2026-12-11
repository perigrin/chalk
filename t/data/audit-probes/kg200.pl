my @a = ('ab', 'cd'); for my $e (@a) { printf "<%s %s>", map { "$_" } @a; $e .= '!'; print "[$e]" } print "[@a]\n";
