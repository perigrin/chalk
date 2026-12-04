my @x = (1, 2); sub c { unshift(@x, 9); "c" } print join(",", map { $_ // "u" } ($x[0], c())[0, 1]), "\n";
