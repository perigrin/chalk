for my $e (unpack 'A2 A2', 'abcd') { $e =~ s/./X/; print "[$e]" } print "\n";
