my %x = (k => 1); sub c { %x = (j => 2); "c" } sub g { join(",", map { $_ // "u" } @_) } print g(keys %x, c()), "\n";
