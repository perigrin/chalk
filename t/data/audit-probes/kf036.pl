my @a = ('ab', 'cd'); for my $e (reverse @a) { substr($e, 0, 1) = 'Q'; print "[$e]" } print "[@a]\n";
