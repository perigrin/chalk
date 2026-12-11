my @a = ('ab', 'cd'); for my $e (@a) { print {*STDOUT} "<$e>"; $e .= '!'; print "[$e]" } print "[@a]\n";
