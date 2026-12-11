my @a = ('ab'); my @b = ('cd'); for my $e (@a, @b) { print STDOUT "<$e>"; $e .= '!'; print "[$e]" } print "[@a @b]\n";
