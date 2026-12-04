my @a = (1,2,3); sub g { $a[0] = 9; join ",", map { $_ // "u" } @_ } print g(shift(@a)), "\n";
