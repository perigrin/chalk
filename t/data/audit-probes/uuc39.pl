use feature 'state'; sub c { state @a; push @a, shift; "@a" } print c(1), "|", c(2), "\n";
