my @a = ('ab', 'cd'); my @b = ('ef'); for my $e (@a, @b) { substr($e, 0, 1, 'Q') } print "[@a @b]\n";
