my @a = ('ab', 'cd'); for my $e (@a[0, 1]) { $e =~ s/./X/; print "[$e]" } print "[@a]\n";
