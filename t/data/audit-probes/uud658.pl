eval { die "a\n" }; sub c { eval { die "b\n" }; "c" } sub f { join ",", map { $_ // "u" } @_ } print f($@, c()), "\n";
