sub f { &g() } sub g { "g:" . scalar(@_) } print f(1, 2), "\n";
