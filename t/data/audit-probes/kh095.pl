our $g = "a"; my $c = 1; for my $i (1, 2) { if ($c) { my ($p, $q) = ($g, $g . "!"); ($g) = ($q); print "[$p][$g]"; } } print "|\n";
