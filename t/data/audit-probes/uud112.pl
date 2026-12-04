my @a = (1,2,3); sub c { unshift @a, 9; "c" } sub f { join ",", map { $_ // "u" } @_ } print f($a[0], c()), "\n";
