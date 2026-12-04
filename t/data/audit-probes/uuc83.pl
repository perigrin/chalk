sub f { "@_" } sub g { @_ = (5); goto &f } print g(1, 2), "\n";
