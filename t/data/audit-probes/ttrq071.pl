sub f { @_ = (1, 2); goto &g } sub g { "g:@_" } print f(9), "\n";
