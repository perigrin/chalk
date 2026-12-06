my @x = (1, 2); sub c { $x[1] = 9; "c" } print join(",", reverse(reverse @x, c())), "\n";
