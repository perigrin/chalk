my @x = ([1], [2]); sub c { $x[1][0] = 9; "c" } sub f { join ",", @_ } sub t { @_ = (map { @$_ } @x, c()); goto &f } print t(), "\n";
