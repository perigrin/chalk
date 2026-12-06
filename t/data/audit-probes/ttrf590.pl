my @x = (1, 2); sub g { push @x, 3; join ",", map { $_ // "u" } @_ } print g(@x), "\n";
