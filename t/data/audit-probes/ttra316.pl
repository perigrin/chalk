my @x = (1, 2); sub c { $x[1] = 9; "c" } my @t = (0); splice(@t, 1, 0, @x[0, 1], c()); print "@t\n";
