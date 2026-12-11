our $g = "a"; my $c = 1; if ($c) { for my $i (1, 2) { my ($p, $q) = ($g, $g . "!"); ($g) = ($q); print "[$p][$g]"; } } print "|\n";
