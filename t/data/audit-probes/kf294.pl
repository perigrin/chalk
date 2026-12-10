my $x = 'ab'; my $y = 'cd'; my $c = 1; for my $e ($c ? $x : $y) { chop $e } print "[$x$y]\n";
