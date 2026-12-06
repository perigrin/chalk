my @x = ([1], [2]); sub c { $x[1][0] = 9; "c" } print sprintf("%s-%s-%s", map { @$_ } @x, c(), "z"), "\n";
