my $x = 'ab'; my $y = 'cd'; for my $r (\($x, $y)) { $$r =~ s/./X/ } print "[$x$y]\n";
