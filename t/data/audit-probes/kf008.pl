my @a = ('ab', 'cd'); for my $e (do { @a }) { $e .= '!'; print "[$e]" } print "[@a]\n";
