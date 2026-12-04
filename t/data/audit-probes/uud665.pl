$! = 1; sub g { $! = 2; join ",", map { $_ // "u" } @_ } print g($!+0), "\n";
