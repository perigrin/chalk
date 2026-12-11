my @a = ('ab', 'cd'); for my $e (@a) { printf "<%s|%s>", $e, $e; $e .= '!'; print "[$e]" } print "[@a]\n";
