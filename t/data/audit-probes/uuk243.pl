my @x = (1, 2); sub c { splice(@x, 0, 0, 7); "c" } my @l = ($x[1], c()); print join(",", map { $_ // "u" } @l), "\n";
