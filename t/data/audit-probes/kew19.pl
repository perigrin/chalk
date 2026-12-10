my @a = ('ab', 'cd'); for my $e (map { $_ } @a) { $e =~ s/./X/; print "[$e]" } print "@a\n";
