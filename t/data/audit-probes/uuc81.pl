sub f { @_ = (7) } sub g { &f; "@_" } print g(1, 2), "\n";
