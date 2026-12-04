my @x = (1, 2); sub c { push(@x, 9); "c" } my ($p, $q) = ($x[-1], c()); print join(",", map { $_ // "u" } $p, $q), "\n";
