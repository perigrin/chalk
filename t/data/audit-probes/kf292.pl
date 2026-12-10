my $x = 'ab'; my $y = 'cd'; my $c = 0; for my $e ($c ? $x : $y) { substr($e, 0, 1) = 'Q' } print "[$x$y]\n";
