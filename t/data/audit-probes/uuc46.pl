use feature 'state'; sub c { state @a = (1,2); push @a, 3; scalar @a } print c(), c(), "\n";
