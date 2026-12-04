my ($x, $y, $s, @a) = (4, 0, "abc"); sub f { "@_" } print f(($y = oct "17"), $y = 5), "\n";
