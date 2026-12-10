my @a = ('ab', 'cd'); for my $i (0 .. $#a) { $a[$i] =~ s/./X/; print "[$a[$i]]" } print "[@a]\n";
