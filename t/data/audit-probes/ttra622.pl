my @x = ([1], [2]); sub c { $x[1][0] = 9; "c" } print join(",", sort(map { @$_ } @x, c())), "\n";
