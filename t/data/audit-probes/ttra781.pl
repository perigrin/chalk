my @x = (2, 1); sub c { $x[1] = 9; "c" } sub f { join ",", @_ } sub t { @_ = (sort { $a <=> $b } @x, c()); goto &f } print t(), "\n";
