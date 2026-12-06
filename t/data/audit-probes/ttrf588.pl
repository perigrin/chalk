my @x = (1, 2); sub g { &h; join ",", map { $_ // "u" } @_ } sub h { $x[1] = 9 } print g(@x[0, 1]), "\n";
