my @a = ('ab', 'cd'); for my $e (@a) { print lc($e), uc $e; $e .= '!'; print "[$e]" } print "[@a]\n";
