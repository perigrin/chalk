my @a = (1,2,3); sub c { $a[0] = 9; "c" } sub f { join ",", map { $_ // "u" } @_ } print f(@a, c()), "\n";
