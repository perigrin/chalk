sub f { local @_ = (7, 8); &g } sub g { "@_" } print f(1), "\n";
