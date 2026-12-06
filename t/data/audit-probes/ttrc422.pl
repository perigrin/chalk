my @x = (1, 2); sub c { $x[0] = 9; "c" } sub g { join(",", map { $_ // "u" } @_) } print g(shift(@x), c()), "\n";
