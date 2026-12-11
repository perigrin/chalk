my @a = ('ab', 'cd'); for my $e (@a, 'ef') { if ($e ne 'ef') { $e =~ s/./X/ } print "[$e]" } print "[@a]\n";
