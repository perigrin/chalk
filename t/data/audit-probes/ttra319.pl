my @x = (1, 2); sub c { $x[1] = 9; "c" } eval { die @x[0, 1], c(), "\n" }; print $@;
