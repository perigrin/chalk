my @x = ([1], [2]); sub c { $x[1][0] = 9; "c" } eval { die map { @$_ } @x, c(), "\n" }; print $@;
