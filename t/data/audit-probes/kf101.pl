sub f { return ('ab') } my @a = ('cd'); for my $e (@a, f()) { $e =~ s/./X/; print "[$e]" } print "[@a]\n";
