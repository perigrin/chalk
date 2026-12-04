$! = 1; sub c { $! = 2; "c" } sub f { join ",", map { $_ // "u" } @_ } print f($!+0, c()), "\n";
