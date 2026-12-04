my @x = (1); sub c { $x[3] = 9; "c" } sub f { join ",", map { $_ // "u" } @_ } print f($x[3], c()), "\n";
