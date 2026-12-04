my @x = (3, 1, 2); sub c { $x[1] = 9; "c" } print join(",", map { $_ // "u" } ((sort { $a <=> $b } @x), c())[0, 1]), "\n";
