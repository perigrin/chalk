my @a = (1, 2); sub c { push @a, 9; "c" } sub f { join ",", @_ } print f(@a, c()), "\n";
