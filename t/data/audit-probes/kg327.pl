my @a = ('ab'); my @b = ('cd'); for my ($p, $q) (@a, @b) { $p .= '!'; print "[$p$q]" } print "[@a @b]\n";
