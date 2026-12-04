my @x = (2, 1); sub c { @x = sort @x; "c" } my @l = ($x[1], c()); print join(",", map { $_ // "u" } @l), "\n";
