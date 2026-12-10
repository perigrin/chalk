my @a = ('ab', 'cd'); my $x = 'ef'; for my $e (@a, $x) { $e =~ s/./X/; print "[$e]" } print "[@a $x]\n";
