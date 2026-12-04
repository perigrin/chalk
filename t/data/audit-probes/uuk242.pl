my @x = (1, 2); sub c { splice(@x, 0, 0, 7); "c" } sub f { join ",", map { $_ // "u" } @_ } print f($x[1], c()), "\n";
