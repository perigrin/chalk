my @a = ('ab', 'cd'); for my $e (reverse @a) { $e =~ s/./X/; print "[$e]" } print "[@a]\n";
