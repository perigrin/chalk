my @x = ([1], [2]); sub c { $x[1][0] = 9; "c" } my @t = (0); splice(@t, 1, 0, map { @$_ } @x, c()); print "@t\n";
