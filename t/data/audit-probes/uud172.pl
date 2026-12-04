my @a = (1,2,3); sub c { $a[1] = 9; "c" } sub f { join ",", map { $_ // "u" } @_ } print f(grep({ $_ > 1 } @a), c()), "\n";
