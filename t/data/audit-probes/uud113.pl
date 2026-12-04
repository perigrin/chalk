my @a = (1,2,3); sub g { unshift @a, 9; join ",", map { $_ // "u" } @_ } print g($a[0]), "\n";
