our ($lo, $hi) = (100, -1); for (4, 9, 2, 7) { $lo = $_ if $_ < $lo; $hi = $_ if $_ > $hi } print "$lo $hi\n";
