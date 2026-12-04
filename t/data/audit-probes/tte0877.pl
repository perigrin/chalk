my @x = (1, 2); sub c { $x[0] = 9; "c" } my @l = reverse((reverse @x), c()); print join(",", map { $_ // "u" } @l), "\n";
