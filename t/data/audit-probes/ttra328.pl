my @x = (1, 2); sub c { $x[1] = 9; "c" } sub f { join ",", @_ } my @w = (@x[0, 1], c()); print f(@w), "\n";
