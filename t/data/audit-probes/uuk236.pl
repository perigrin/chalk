my @x = (2, 1); sub c { @x = sort @x; "c" } sub f { join ",", map { $_ // "u" } @_ } print f($x[1], c()), "\n";
