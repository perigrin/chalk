my @a = ('ab', 'cd'); for my $e (@a, 'ef') { next if $e eq 'ef'; $e =~ s/./X/; print "[$e]" } print "[@a]\n";
