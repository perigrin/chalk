sub f { shift() + shift() } sub g { shift(@_) . pop(@_) . "@_" } print f(1, 2), g(1, 2, 3), "\n";
