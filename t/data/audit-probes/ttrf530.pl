my @x = (1, 2); package O { sub m { shift; $_++ for @x; join ",", map { $_ // "u" } @_ } } print O->m($x[0]), "\n";
