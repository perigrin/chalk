my @x = (1, 2); package O { sub m { shift; unshift @x, 0; join ",", map { $_ // "u" } @_ } } print O->m(@x), "\n";
