my @x = (2, 1); sub g { @x = sort @x; join ",", map { $_ // "u" } @_ } print g($x[1]), "\n";
