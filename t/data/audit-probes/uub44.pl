my ($x, $y, $s, @a) = (4, 0, "abc"); sub f { "@_" } print f(($y = hex "ff"), $y = 5), "\n";
