use feature 'state'; sub c { state $n = 10; $n-- } sub d { state $n = 0; $n += 2 } print c(), d(), c(), d(), "\n";
