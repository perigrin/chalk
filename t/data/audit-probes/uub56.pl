my ($x, $y, $s, @a) = (4, 0, "abc"); sub f { "@_" } print f(($y = $x << 1), $y = 5), "\n";
