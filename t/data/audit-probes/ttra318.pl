my @x = (1, 2); sub c { $x[1] = 9; "c" } printf("%s-%s-%s\n", @x[0, 1], c(), "z");
