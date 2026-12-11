my @a = ('ab', 'cd'); for my $e (@a) { $e .= '!'; printf "<%s|%s>", $e, $e; print "[$e]" } print "[@a]\n";
