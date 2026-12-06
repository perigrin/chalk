my @x = (1, 2); sub c { $x[0] = 9; "c" } print join(",", map { $_ // "u" } shift(@x), c()), "\n";
