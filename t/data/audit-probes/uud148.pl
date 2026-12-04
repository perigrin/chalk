my @a = (1,2,3); sub c { $a[1] = 9; "c" } sub f { join ",", map { $_ // "u" } @_ } print f((1, @a)[2], c()), "\n";
