$, = ""; sub c { $0 = "z"; "c" } sub f { join ",", map { $_ // "u" } @_ } print f($0 ne "", c()), "\n";
