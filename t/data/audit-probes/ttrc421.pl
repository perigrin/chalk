my @x = (1, 2); sub c { $x[0] = 9; "c" } sub g { c(); join(",", map { $_ // "u" } @_) } print g(shift(@x)), "\n";
