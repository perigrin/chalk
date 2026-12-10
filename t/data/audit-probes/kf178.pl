my @a = ('ab', 'cd'); my $x = 'ef'; for my $e (@a, lc $x) { $e =~ s/./X/; print "[$e]" } print "[@a $x]\n";
