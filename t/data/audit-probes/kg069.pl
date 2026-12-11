my @a = ('ab'); my @b = ('cd'); for my $e (@a, @b) { printf "<%s>", $e; $e .= '!'; print "[$e]" } print "[@a @b]\n";
