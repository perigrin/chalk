my @x = (1, 2); sub c { $x[1] = 9; "c" } my @t = (@x[0, 1], scalar(c())); print "@t\n";
