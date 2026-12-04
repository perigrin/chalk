my @x = (1); sub c { $x[3] = 9; "c" } my @l = ($x[3], c()); print join(",", map { $_ // "u" } @l), "\n";
