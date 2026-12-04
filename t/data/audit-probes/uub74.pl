my ($x, $y, $s, @a) = (4, 0, "abc"); sub f { "@_" } print f(($y = atan2(0, 1)), $y = 5), "\n";
