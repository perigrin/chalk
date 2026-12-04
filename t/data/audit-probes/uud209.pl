my @a = (1,2,3); sub g { push @a, 9; join ",", map { $_ // "u" } @_ } print g(scalar(@a)), "\n";
