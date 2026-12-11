my @a = ('ab', 'cd'); for my $e (@a) { printf "<%s>", $e; $e .= '!'; print "[$e]" } print "[@a]\n";
