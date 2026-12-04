sub f { "@_" } sub g { goto &f } print g(1, 2), "\n";
