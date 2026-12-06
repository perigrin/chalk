my @x = ([1], [2]); sub c { $x[1][0] = 9; "c" } my @t = (map { @$_ } @x, eval { c() }); print "@t\n";
