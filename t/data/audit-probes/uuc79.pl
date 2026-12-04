sub f { $_[0] = 9 } sub g { &f; "@_" } print g(1, 2), "\n";
