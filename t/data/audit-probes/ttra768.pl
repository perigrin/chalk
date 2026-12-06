my @x = (2, 1); sub c { $x[1] = 9; "c" } printf("%s-%s-%s\n", sort { $a <=> $b } @x, c(), "z");
