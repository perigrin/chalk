my @x = (2, 1); sub c { $x[1] = 9; "c" } sub f { join ",", @_ } print &f(sort { $a <=> $b } @x, c()), "\n";
