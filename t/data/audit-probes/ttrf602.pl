my @x = (1, 2); sub g { unshift @x, 0; join ",", map { $_ // "u" } @_ } print g(@x), "\n";
