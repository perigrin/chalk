my @a = ('ab', 'cd'); for my $e (@a) { printf STDOUT "<%s>", $e; $e .= '!'; print "[$e]" } print "[@a]\n";
