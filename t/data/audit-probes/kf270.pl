my @a = ('ab'); for my $e ((@a) x 2) { $e =~ s/a/A/; print "[$e]" } print "[@a]\n";
