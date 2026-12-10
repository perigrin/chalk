my @a = ('ab', 'cd'); for my $e (map { uc } @a) { $e =~ s/A/z/; print "[$e]" } print "[@a]\n";
