my @x = ([1], [2]); sub c { $x[1][0] = 9; "c" } sub f { my @c = @_; join ",", @c } print f(map { @$_ } @x, c()), "\n";
