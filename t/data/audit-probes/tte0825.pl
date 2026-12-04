my ($x, $y) = (1, 2); sub c { $y = 9; "c" } print sprintf("%s|%s", ($x, $y), c()), "\n";
