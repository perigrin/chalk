my @x = (1, 2); sub c { $x[0] = 9; "c" } print sprintf("%s|%s", (grep { 1 } @x), c()), "\n";
