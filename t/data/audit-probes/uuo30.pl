our @x = (1); sub f { "@_" } print f($x[0], $x[0] = 9), "\n";
