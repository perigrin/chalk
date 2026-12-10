my @a = ('ab'); for my $e ((@a) x 2) { $e .= '!'; print "[$e]" } print "[@a]\n";
