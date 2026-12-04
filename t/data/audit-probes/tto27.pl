my ($x, $y, $z) = (1, 2, 3); sub f { join(",", @_) } print f($z, (($x, $y, $z) = ($z, $x, $y))), "\n";
