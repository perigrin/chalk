my @a = ('ab', 'cd'); for my $e (my @t = @a) { $e =~ s/./X/; print "[$e]" } print "[@a]\n";
