my @a = ('ab', 'cd'); for my $e (reverse @a) { vec($e, 0, 8) = 81; print "[$e]" } print "[@a]\n";
