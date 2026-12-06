my @x = (2, 1); sub c { $x[1] = 9; "c" } sub f { join ",", @_ } my @w = (sort { $a <=> $b } @x, c()); print f(@w), "\n";
