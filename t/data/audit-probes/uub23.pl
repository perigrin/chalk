my ($x, $y, $s, @a) = (4, 0, "abc"); sub f { "@_" } print f(($y = length $s), $y = 5), "\n";
