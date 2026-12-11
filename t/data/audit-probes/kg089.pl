my @a = ('ab', 'cd'); for my $e (@a) { printf "<%s %s>", $e, "x"; $e .= '!'; print "[$e]" } print "[@a]\n";
