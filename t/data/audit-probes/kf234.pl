my @a = ('ab', 'cd'); my $i = 0; for my $e (@a[$i, $i + 1]) { $e =~ s/./X/; print "[$e]" } print "[@a]\n";
