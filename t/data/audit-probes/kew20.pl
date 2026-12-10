my @a = ('ab', 'cd'); for my $e (grep { 1 } @a) { $e =~ s/./X/; print "[$e]" } print "@a\n";
