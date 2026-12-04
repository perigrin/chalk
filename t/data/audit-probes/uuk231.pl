my @x = (1, 2); sub c { @x = reverse @x; "c" } my @l = ($x[1], c()); print join(",", map { $_ // "u" } @l), "\n";
