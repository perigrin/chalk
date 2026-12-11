my @a = ('ab'); my @b = ('cd'); for my $e (@a, @b) { s/^/X/ for $e; print "[$e]"; } print "[@a @b]\n";
