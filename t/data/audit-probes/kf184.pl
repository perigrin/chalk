my @a = ('ab', 'cd'); for my $e (@a, 'ef') { chop $e unless $e eq 'ef' } print "[@a]\n";
