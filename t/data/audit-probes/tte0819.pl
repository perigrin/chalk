my ($x, $y) = (1, 2); sub c { $y = 9; "c" } my ($p, $q) = (($x, $y), c()); print join(",", map { $_ // "u" } $p, $q), "\n";
