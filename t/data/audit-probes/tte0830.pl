my ($x, $y) = (1, 2); sub c { $y = 9; "c" } my @l = map { $$_ } \(($x, $y), c()); print join(",", map { $_ // "u" } @l), "\n";
