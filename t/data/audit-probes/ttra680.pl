my @x = (1, 2); sub c { $x[1] = 9; "c" } sub f { join ",", @_ } print &f(reverse @x, c()), "\n";
