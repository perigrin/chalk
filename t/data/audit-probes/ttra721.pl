my @x = (1, 2); sub c { $x[1] = 9; "c" } print join(",", reverse(grep { 1 } @x, c())), "\n";
