my @x = (1, 2); sub c { $x[1] = 9; "c" } print sprintf("%s-%s-%s", reverse @x, c(), "z"), "\n";
