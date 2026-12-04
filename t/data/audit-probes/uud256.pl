my $x = 1; sub c { $x = 9; "c" } sub f { join ",", map { $_ // "u" } @_ } print f((1 ? $x : 0), c()), "\n";
