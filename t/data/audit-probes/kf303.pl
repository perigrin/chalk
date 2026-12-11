my @a = ('ab', 'cd'); for my $e (@a, 'ef') { substr($e, 0, 1, 'Q') unless $e eq 'ef' } print "[@a]\n";
