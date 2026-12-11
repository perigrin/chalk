our $g = "a"; my $c = 1; if ($c) { my ($p, $q) = ($g, $g . "!"); ($g) = ($q); print "[$p][$g]"; } print "|\n";
