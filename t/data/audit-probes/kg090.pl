my @a = ('ab', 'cd'); for my $e (@a) { $e .= '!'; printf "<%s %s>", $e, "x"; print "[$e]" } print "[@a]\n";
