my @x = (1, 2); package O { sub m { shift; push @x, 3; join ",", map { $_ // "u" } @_ } } print O->m(@x), "\n";
