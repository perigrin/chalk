my @a = ('ab', 'cd'); for my $e (@a) { $e .= '!'; printf "<%s>", $e; print "[$e]" } print "[@a]\n";
