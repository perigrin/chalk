my @a = ('cd', 'ab'); for my $e (sort @a) { $e =~ s/./X/; print "[$e]" } print "[@a]\n";
