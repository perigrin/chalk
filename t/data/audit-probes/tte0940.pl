my @x = (1, 2); sub c { push(@x, 9); "c" } print join(",", map { $_ // "u" } (pop(@x), c())[0, 1]), "\n";
