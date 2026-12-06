my @x = (1, 2); sub c { $x[1] = 9; "c" } my @t = (1 ? (grep { 1 } @x, c()) : ()); print "@t\n";
