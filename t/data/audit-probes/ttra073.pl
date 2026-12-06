our @x = (1, 2); sub c { $x[1] = 9; "c" } print join(",", sort(@x, c())), "\n";
