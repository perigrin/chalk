my @a = ('ab'); my @b = ('cd'); for my $e (@a, @b) { ($e, my $t) = ('z', 1); print "[$e]"; } print "[@a @b]\n";
