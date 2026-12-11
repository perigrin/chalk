our $g = "a"; my $i = 0; while ($i++ < 2) { my ($p, $q) = ($g, $g . "!"); ($g) = ($q); print "[$p][$g]"; } print "|\n";
