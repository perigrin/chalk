my @x = (1, 2); sub g { @x = reverse @x; join ",", map { $_ // "u" } @_ } print g($x[1]), "\n";
