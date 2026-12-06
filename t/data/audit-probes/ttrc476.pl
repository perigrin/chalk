my %x = (k => 1); sub c { %x = (j => 2); "c" } print keys %x, c(), "\n";
