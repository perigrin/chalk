my @x = ([1], [2]); sub c { $x[1][0] = 9; "c" } my @t = (0); unshift @t, map { @$_ } @x, c(); print "@t\n";
