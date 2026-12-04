my @a = (1,2,3); sub c { push @a, 9; "c" } sub f { join ",", map { $_ // "u" } @_ } print f(scalar(@a), c()), "\n";
