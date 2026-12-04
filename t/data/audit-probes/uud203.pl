my @a = (1,2,3); sub g { $a[1] = 9; join ",", map { $_ // "u" } @_ } print g((grep { 1 } @a)[1]), "\n";
