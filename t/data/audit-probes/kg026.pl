my @a = ('ab', 'cd'); for my $e (@a) { $e .= '!'; print join(",", "<", $e, ">"); print "[$e]" } print "[@a]\n";
