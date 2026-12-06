my @x = (1, 2); sub c { $x[1] = 9; "c" } my @t = (0); splice(@t, 1, 0, grep { 1 } @x, c()); print "@t\n";
