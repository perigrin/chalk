my @a = ('ab', 'cd'); for my $e (@a) { print join(",", "<", $e, ">"); $e .= '!'; print "[$e]" } print "[@a]\n";
