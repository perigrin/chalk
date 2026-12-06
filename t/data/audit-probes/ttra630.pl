my @x = ([1], [2]); sub c { $x[1][0] = 9; "c" } sub f { join ",", @_ } print &f(map { @$_ } @x, c()), "\n";
