my $x = 'ab'; my $y = 'cd'; my $c = 1; for my $e ($c ? $x : $y) { $e =~ s/./X/ } print "[$x$y]\n";
