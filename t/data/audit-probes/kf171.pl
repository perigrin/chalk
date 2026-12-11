my @a = ('ab', 'cd'); for my $e (@a, 'ef') { $e =~ s/./X/ unless $e eq 'ef' } print "[@a]\n";
