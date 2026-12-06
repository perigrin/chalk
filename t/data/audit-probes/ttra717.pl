my @x = (1, 2); sub c { $x[1] = 9; "c" } print sprintf("%s-%s-%s", grep { 1 } @x, c(), "z"), "\n";
