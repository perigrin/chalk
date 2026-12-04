my @x = (1); sub g { $x[3] = 9; join ",", map { $_ // "u" } @_ } print g($x[3]), "\n";
