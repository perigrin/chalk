my @a = ('ab', 'cd'); for my $e (@a, 'ef') { $e =~ s/./X/ if $e ne 'ef' } print "[@a]\n";
