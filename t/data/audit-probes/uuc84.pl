sub f { (caller(0))[3] } sub g { f() } print g(), "\n";
