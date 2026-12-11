my @a = ('ab'); my @b = ('cd'); for my $e (@a, @b) { my @x = map { $_ .= '!' } $e; print "[$e]"; } print "[@a @b]\n";
