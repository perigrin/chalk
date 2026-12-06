my @x = (1, 2); package O { sub m { shift; @x[0, 1] = (8, 9); join ",", map { $_ // "u" } @_ } } print O->m($x[0]), "\n";
