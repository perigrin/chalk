my $x = 'ab'; my $y = 'cd'; my $c = 1; for my $e ($c ? $x : $y) { $e =~ s/a/A/; print "[$e]" } print "[$x$y]\n";
