my @x = (1, 2); sub c { push(@x, 9); "c" } my ($p, $q) = (scalar(@x), c()); print join(",", map { $_ // "u" } $p, $q), "\n";
