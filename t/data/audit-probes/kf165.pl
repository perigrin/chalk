sub g { $_[0] .= '!' } my $x = 'ab'; my $y = 'cd'; my $c = 1; for my $e ($c ? $x : $y) { g($e); print "[$e]" } print "[$x$y]\n";
