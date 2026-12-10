for my $e (unpack 'A2 A2', 'abcd') { $e .= '!'; print "[$e]" } print "\n";
