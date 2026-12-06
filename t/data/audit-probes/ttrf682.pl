my %x = (k => 1); sub g { &h; join ",", map { $_ // "u" } @_ } sub h { $x{k} = 9 } print g(values %x), "\n";
