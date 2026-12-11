my @a = ('ab', 'cd'); for my $e (@a) { print +(uc $e, $e)[0]; $e .= '!'; print "[$e]" } print "[@a]\n";
