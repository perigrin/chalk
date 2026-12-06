my @x = ([1], [2]); sub c { $x[1][0] = 9; "c" } my @t = (map { @$_ } @x, (1 ? c() : 0)); print "@t\n";
