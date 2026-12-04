my @x = (1, 2); sub c { $x[0] = 9; "c" } print sprintf("%s|%s", (reverse @x), c()), "\n";
