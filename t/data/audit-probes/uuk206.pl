my @x = (1, 2); sub c { unshift @x, 9; "c" } sub f { join ",", map { $_ // "u" } @_ } print f(@x, c()), "\n";
