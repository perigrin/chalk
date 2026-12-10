my @a = ("ab\n", "cd\n"); for my $e (reverse @a) { chomp $e; print "[$e]" } print "[@a]\n";
