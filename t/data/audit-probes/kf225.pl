my @a = ('ab', 'cd'); while (my $x = pop @a) { $x =~ s/./X/; print "[$x]" } print "\n";
