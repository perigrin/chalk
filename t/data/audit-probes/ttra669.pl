my @x = (1, 2); sub c { $x[1] = 9; "c" } eval { die reverse @x, c(), "\n" }; print $@;
