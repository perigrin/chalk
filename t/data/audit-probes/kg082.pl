my @a = ('ab', 'cd'); for my $e (@a) { $e .= '!'; printf STDOUT "<%s>", $e; print "[$e]" } print "[@a]\n";
