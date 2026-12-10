my @a = ('ab', 'cd'); for my $e (grep { /a/ } @a) { $e =~ s/a/A/; print "[$e]" } print "[@a]\n";
