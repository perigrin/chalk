my @x = (1, 2); sub c { push @x, 9; "c" } sub f { join ",", map { $_ // "u" } @_ } print f($x[-1], c()), "\n";
