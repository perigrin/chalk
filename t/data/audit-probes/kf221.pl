my @a = ("ab\n", "cd\n"); while (my $x = shift @a) { chomp $x; print "[$x]" } print "\n";
