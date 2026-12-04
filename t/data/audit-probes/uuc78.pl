sub f { shift } sub g { &f; "@_" } print g(1, 2), "\n";
