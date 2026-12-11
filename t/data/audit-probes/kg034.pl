my @a = ('ab', 'cd'); for my $e (@a) { $e .= '!'; print lc($e), uc $e; print "[$e]" } print "[@a]\n";
