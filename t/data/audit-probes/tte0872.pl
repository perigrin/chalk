my @x = (1, 2); sub c { $x[0] = 9; "c" } print join(",", map { $_ // "u" } ((reverse @x), c())[0, 1]), "\n";
