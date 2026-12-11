my @a = ('ab', 'cd'); for my $e (@a) { printf "<%s>", (lc($e), $e)[1]; $e .= '!'; print "[$e]" } print "[@a]\n";
