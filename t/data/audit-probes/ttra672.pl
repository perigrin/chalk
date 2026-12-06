my @x = (1, 2); sub c { $x[1] = 9; "c" } print join(",", sort(reverse @x, c())), "\n";
