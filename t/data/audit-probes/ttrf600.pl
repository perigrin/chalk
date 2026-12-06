my @x = (1, 2); sub g { &h; join ",", map { $_ // "u" } @_ } sub h { push @x, 3 } print g(@x), "\n";
