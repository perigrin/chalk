my @a = ('ab', 'cd'); for my $e (@a, 'ef') { last if $e eq 'ef'; $e =~ s/./X/ } print "[@a]\n";
