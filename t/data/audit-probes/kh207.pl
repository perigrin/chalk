my @a = ('ab', 'cd'); for my $e (@a) { substr($e, 0, 1, 'Z') } print "[@a]\n";
