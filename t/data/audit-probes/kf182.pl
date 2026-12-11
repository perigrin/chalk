my @a = ('ab', 'cd'); for my $e (@a, 'ef') { $e eq 'ef' or $e =~ s/./X/ } print "[@a]\n";
