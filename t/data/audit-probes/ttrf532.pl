my @x = (1, 2); sub g { &h; join ",", map { $_ // "u" } @_ } sub h { $_++ for @x } print g($x[0]), "\n";
