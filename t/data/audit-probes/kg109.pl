use feature "say"; my @a = ('ab'); my @b = ('cd'); for my $e (@a, @b) { say "<$e>"; $e .= '!'; print "[$e]" } print "[@a @b]\n";
