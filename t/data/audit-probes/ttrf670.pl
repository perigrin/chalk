my %x = (k => 1); sub g { $x{k} = 9; join ",", map { $_ // "u" } @_ } print g(values %x), "\n";
