my @x = (1, 2); sub c { $x[1] = 9; "c" } printf("%s-%s-%s\n", grep { 1 } @x, c(), "z");
