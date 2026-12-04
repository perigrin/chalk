my @x = (3, 1, 2); sub c { $x[1] = 9; "c" } print sprintf("%s|%s", (sort { $a <=> $b } @x), c()), "\n";
