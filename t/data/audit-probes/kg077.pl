my @a = ('ab'); my @b = ('cd'); for my $e (@a, @b) { printf "<%s|%s>", $e, $e; $e .= '!'; print "[$e]" } print "[@a @b]\n";
