our @x = (1, 2); sub c { $x[1] = 9; "c" } print join(",", reverse(@x, c())), "\n";
