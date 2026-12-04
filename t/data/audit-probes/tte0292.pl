my @x = (1, 2); sub c { $x[1] = 9; "c" } my ($p, $q) = (@x[0, 1], c()); print join(",", map { $_ // "u" } $p, $q), "\n";
