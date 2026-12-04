my @x = (1, 2); sub c { $x[1] = 9; "c" } my @l = grep { defined } @x[0, 1], c(); print join(",", map { $_ // "u" } @l), "\n";
