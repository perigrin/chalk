my @a = ('ab', 'cd'); for my $e (reverse @a) { my $r = \$e; $$r =~ s/./X/; print "[$e]" } print "[@a]\n";
