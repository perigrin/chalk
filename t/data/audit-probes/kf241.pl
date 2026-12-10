my $x = 'ab'; my $y = 'cd'; for my $e (1 ? ($x, $y) : ()) { $e =~ s/./X/; print "[$e]" } print "[$x$y]\n";
