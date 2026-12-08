my ($p, $q) = (0, 1); for (1 .. 10) { ($p, $q) = ($q, $p + $q) } print "$p\n";
