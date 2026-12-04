my @x = (1, 2); sub c { $x[0] = 9; "c" } my @l = grep { defined } (reverse @x), c(); print join(",", map { $_ // "u" } @l), "\n";
