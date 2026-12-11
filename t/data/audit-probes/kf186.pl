my @a = ('ab', 'cd'); for my $e (@a[0, 1], 'ef') { $e =~ s/./X/ unless $e eq 'ef' } print "[@a]\n";
