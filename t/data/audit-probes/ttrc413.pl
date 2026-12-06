my @x = (1, 2); sub c { $x[1] = 9; "c" } print join(",", map { $_ // "u" } $x[$#x], c()), "\n";
