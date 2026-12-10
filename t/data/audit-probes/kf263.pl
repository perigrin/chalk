my $x = 'ab'; my $y = 'cd'; for my $r (\($x, $y)) { $$r .= '!' } print "[$x$y]\n";
