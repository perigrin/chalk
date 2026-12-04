sub f { (caller(1))[3] } sub g { f() } print g(), "\n";
