our %x = (a => 1); sub f { "@_" } print f($x{a}, $x{a} = 9), "\n";
