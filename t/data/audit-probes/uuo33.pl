our $x = 1; sub f { "@_" } sub g { local $x = 3; f($x, $x = 9) } print g(), "$x\n";
