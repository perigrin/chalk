my @x = (1, 2); sub c { push(@x, 9); "c" } print join(",", map { $_ // "u" } ($x[-1], c())[0, 1]), "\n";
