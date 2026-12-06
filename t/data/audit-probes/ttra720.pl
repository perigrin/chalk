my @x = (1, 2); sub c { $x[1] = 9; "c" } print STDOUT grep { 1 } @x, c(), "\n";
