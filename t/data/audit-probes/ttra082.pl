our @x = (1, 2); sub c { $x[1] = 9; "c" } sub f { join ",", @_ } sub t { @_ = (@x, c()); goto &f } print t(), "\n";
