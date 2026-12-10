my $x = 'ab'; for my $e (lc $x) { substr($e, 0, 1, 'Q'); print "[$e $x]" } print "\n";
