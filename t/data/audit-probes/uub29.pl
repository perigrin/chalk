my ($x, $y, $s, @a) = (4, 0, "abc"); sub f { "@_" } print f(($y = rindex($s, "b")), $y = 5), "\n";
