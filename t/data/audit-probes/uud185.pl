my @a = (1,2,3); sub g { $a[1] = 9; join ",", map { $_ // "u" } @_ } print g(map({ $_ + 0 } @a)), "\n";
