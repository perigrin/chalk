my %x = (k => 1); sub c { $x{k} = 9; "c" } sub g { join(",", map { $_ // "u" } @_) } print g(values %x, c()), "\n";
