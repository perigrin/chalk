my ($x, $y) = (1, 2); sub c { $y = 9; "c" } print join(",", map { $_ // "u" } (($x, $y), c())[0, 1]), "\n";
