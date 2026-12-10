my @a = ('ab', 'cd'); while (my $x = shift @a) { $x =~ s/./X/; print "[$x @a]" } print "\n";
