my @x = ([1], [2]); sub c { $x[1][0] = 9; "c" } printf("%s-%s-%s\n", map { @$_ } @x, c(), "z");
