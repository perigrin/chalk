use feature "say"; my @a = ('ab', 'cd'); for my $e (@a) { say "<$e>"; $e .= '!'; print "[$e]" } print "[@a]\n";
