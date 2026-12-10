my @a = ('ab'); for my $e (do { 1; @a }) { $e .= '!'; print "[$e]" } print "[@a]\n";
