my @x = (1, 2); sub c { $x[1] = 9; "c" } sub f { join ",", @_ } my @w = (grep { 1 } @x, c()); print f(@w), "\n";
