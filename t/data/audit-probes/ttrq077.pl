sub f { &g; "@_" } sub g { push @_, 9 } print f(1), "\n";
