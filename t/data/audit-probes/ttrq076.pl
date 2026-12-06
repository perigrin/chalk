sub f { &g; "@_" } sub g { shift; 1 } print f(1, 2, 3), "\n";
