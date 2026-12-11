my @a = ('ab'); my @b = ('cd'); for my $e (@a, @b) { print lc($e), uc $e; $e .= '!'; print "[$e]" } print "[@a @b]\n";
