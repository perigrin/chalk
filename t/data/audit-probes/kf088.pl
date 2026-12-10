my @a = ('ab', 'cd'); for my $e (@a[1, 0]) { $e =~ tr/a-z/A-Z/; print "[$e]" } print "[@a]\n";
