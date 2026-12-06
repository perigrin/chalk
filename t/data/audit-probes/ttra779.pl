my @x = (2, 1); sub c { $x[1] = 9; "c" } sub f { my @c = @_; join ",", @c } print f(sort { $a <=> $b } @x, c()), "\n";
