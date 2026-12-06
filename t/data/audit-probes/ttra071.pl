our @x = (1, 2); sub c { $x[1] = 9; "c" } print STDOUT @x, c(), "\n";
