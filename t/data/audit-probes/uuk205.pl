my @x = (1, 2); sub g { unshift @x, 9; join ",", map { $_ // "u" } @_ } print g(@x), "\n";
