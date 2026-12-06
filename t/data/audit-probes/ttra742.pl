my @x = (1, 2); sub c { $x[1] = 9; "c" } my @t = (grep { 1 } @x, scalar(c())); print "@t\n";
