our @x = (1, 2); sub c { $x[1] = 9; "c" } sub f { join ",", @_ } my @w = (@x, c()); print f(@w), "\n";
