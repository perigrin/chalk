my $x = 'ab'; my $y = 'cd'; my $c = 0; for my $e ($c ? $x : $y) { $e .= '!'; print "[$e]" } print "[$x$y]\n";
