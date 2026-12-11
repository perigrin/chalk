my @a = ('ab', 'cd'); for my $e (@a) { printf "<%s %s>", @a; $e .= '!'; print "[$e]" } print "[@a]\n";
