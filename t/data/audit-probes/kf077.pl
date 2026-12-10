my @a = ('ab', 'cd'); for my $e (reverse @a) { $e =~ tr/a-z/A-Z/; print "[$e]" } print "[@a]\n";
