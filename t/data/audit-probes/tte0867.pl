my @x = (3, 1, 2); sub c { $x[1] = 9; "c" } my @l = grep { defined } (sort { $a <=> $b } @x), c(); print join(",", map { $_ // "u" } @l), "\n";
