sub f { "@_" } sub g { &f() } print "[", g(1, 2), "]\n";
