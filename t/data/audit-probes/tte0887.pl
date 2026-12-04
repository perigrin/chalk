my @x = (1, 2); sub c { $x[0] = 9; "c" } my ($p, $q) = ((grep { 1 } @x), c()); print join(",", map { $_ // "u" } $p, $q), "\n";
