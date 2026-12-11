use feature "say"; my @a = ('ab', 'cd'); for my $e (@a) { $e .= '!'; say "<$e>"; print "[$e]" } print "[@a]\n";
