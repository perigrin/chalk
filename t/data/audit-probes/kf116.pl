my $x = 'ab'; my $y = 'cd'; my $c = 1; for my $e ($c ? $x : $y) { substr($e, 0, 1, 'Q'); print "[$e]" } print "[$x$y]\n";
