$_ = 1; sub g { $_ = 9; join ",", map { $_ // "u" } @_ } print g(map({ $_ } $_)), "\n";
