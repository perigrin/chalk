my @x = (1, 2); sub c { push(@x, 9); "c" } print join(",", map { $_ // "u" } (scalar(@x), c())[0, 1]), "\n";
