my @x = (1, 2); sub c { $x[1] = 9; "c" } my @t = (reverse @x, scalar(c())); print "@t\n";
