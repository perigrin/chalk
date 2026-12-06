my @x = ([1], [2]); sub c { $x[1][0] = 9; "c" } my @t = (map { @$_ } @x, map { c() } 1); print "@t\n";
