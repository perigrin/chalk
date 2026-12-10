my @a = ('ab'); my @b = ('cd'); for my $e (@a, @b) { $e =~ s/./X/; print "[$e]" } print "[@a @b]\n";
