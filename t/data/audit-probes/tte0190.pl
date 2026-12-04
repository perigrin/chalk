my @x = (1, 2); sub c { unshift(@x, 9); "c" } my ($p, $q) = ($x[0], c()); print join(",", map { $_ // "u" } $p, $q), "\n";
