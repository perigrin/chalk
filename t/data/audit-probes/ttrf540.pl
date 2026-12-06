my @x = (1, 2); print join(",", map { $x[1] = 9; $_ // "u" } $x[-1]), "\n";
