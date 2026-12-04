my @x = (1, 2); sub c { $x[1] = 9; "c" } print join(",", map { $_ // "u" } (@x[0, 1], c())[0, 1]), "\n";
