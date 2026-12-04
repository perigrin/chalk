my @x = (1, 2); sub g { splice(@x, 0, 0, 7); join ",", map { $_ // "u" } @_ } print g($x[1]), "\n";
