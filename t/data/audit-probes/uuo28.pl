our $x = 1; sub f { "@_" } print f($x, $x++), f($x, ++$x), "\n";
