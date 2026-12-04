sub f { push @_, 3 } sub g { &f; "@_" } print g(1, 2), "\n";
