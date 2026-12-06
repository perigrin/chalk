my @x = (1, 2); sub c { push @x, 3; "c" } sub g { join(",", map { $_ // "u" } @_) } print g($x[-1], c()), "\n";
