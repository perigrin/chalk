my @x = ([1], [2]); sub c { $x[1][0] = 9; "c" } sub f { join ",", @_ } my @w = (map { @$_ } @x, c()); print f(@w), "\n";
