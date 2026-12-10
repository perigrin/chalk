my @a = ('ab', 'cd'); for my $e (values @a) { $e =~ s/./X/; print "[$e]" } print "[@a]\n";
