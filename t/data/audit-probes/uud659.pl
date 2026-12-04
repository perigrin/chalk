eval { die "a\n" }; sub g { eval { die "b\n" }; join ",", map { $_ // "u" } @_ } print g($@), "\n";
