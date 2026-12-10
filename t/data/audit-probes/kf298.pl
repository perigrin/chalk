my @a = ('ab', 'cd'); for my $e (@a, 1 + 1) { $e .= '!' } print "[@a]\n";
