my @x = (1, 2); sub c { $x[1] = 9; "c" } sub f { my @c = @_; join ",", @c } print f(reverse @x, c()), "\n";
