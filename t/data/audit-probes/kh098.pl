our $g = "a"; my @o = map { my ($p, $q) = ($g, $g . "!"); ($g) = ($q); print "[$p][$g]"; 0 } 1, 2; print "|\n";
