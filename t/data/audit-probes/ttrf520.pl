my @x = (1, 2); sub g { $_++ for @x; join ",", map { $_ // "u" } @_ } print g($x[0]), "\n";
