$_ = 1; sub c { $_ = 9; "c" } sub f { join ",", map { $_ // "u" } @_ } print f(map({ $_ } $_), c()), "\n";
