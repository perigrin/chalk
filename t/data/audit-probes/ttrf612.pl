my @x = (1, 2); sub g { &h; join ",", map { $_ // "u" } @_ } sub h { unshift @x, 0 } print g(@x), "\n";
