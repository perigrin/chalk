my @a = ('ab', 'cd'); for my $e (do { @a }) { $e =~ s/./X/; print "[$e]" } print "[@a]\n";
