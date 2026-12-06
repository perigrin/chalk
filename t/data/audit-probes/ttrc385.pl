my @x = (1, 2); sub c { push @x, 3; "c" } sub g { c(); join(",", map { $_ // "u" } @_) } print g(scalar(@x)), "\n";
