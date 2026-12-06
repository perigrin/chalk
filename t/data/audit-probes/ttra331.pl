my @x = (1, 2); sub c { $x[1] = 9; "c" } sub f { join ",", @_ } sub t { @_ = (@x[0, 1], c()); goto &f } print t(), "\n";
