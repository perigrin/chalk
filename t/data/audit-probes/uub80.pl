my ($x, $y, $s, @a) = (4, 0, "abc"); sub f { "@_" } print f(($y = $x x 2), $y = 5), "\n";
