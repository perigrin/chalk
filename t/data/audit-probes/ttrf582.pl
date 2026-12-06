my @x = (1, 2); print join(",", map { $x[1] = 9; $_ // "u" } @x[0, 1]), "\n";
