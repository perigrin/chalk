our @x = (1, 2); sub c { $x[1] = 9; "c" } eval { die @x, c(), "\n" }; print $@;
