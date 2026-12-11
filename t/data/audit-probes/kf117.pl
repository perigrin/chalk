my $x = 'ab'; for my $e (do { $x }) { substr($e, 0, 1, 'Q'); print "[$e]" } print "[$x]\n";
