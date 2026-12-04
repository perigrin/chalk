my ($x, $y) = (1, 2); sub c { $y = 9; "c" } my @l = grep { defined } ($x, $y), c(); print join(",", map { $_ // "u" } @l), "\n";
