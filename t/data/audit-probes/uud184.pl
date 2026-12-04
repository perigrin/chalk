my @a = (1,2,3); sub c { $a[1] = 9; "c" } sub f { join ",", map { $_ // "u" } @_ } print f(map({ $_ + 0 } @a), c()), "\n";
