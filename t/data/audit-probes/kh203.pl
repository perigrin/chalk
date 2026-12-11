my @a = ('ab', 'cd'); for my $e (@a) { vec($e, 1, 8) = 90 } print "[@a]\n";
