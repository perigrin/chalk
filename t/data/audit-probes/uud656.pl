eval { die "a\n" }; sub f { join ",", map { $_ // "u" } @_ } print f($@, eval { die "b\n" }), "\n";
