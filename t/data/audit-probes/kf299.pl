my @a = ('ab', 'cd'); for my $e (@a, ()) { $e =~ s/./X/ } print "[@a]\n";
