my @a = ('ab'); my @b = ('cd'); for my $e (@a, @b) { vec($e, 0, 8) = 81; print "[$e]"; } print "[@a @b]\n";
