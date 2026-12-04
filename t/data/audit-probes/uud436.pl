my $x = "a"; sub c { $x = 9; "c" } sub f { join ",", map { $_ // "u" } @_ } print f(substr($x, 0, 1), c()), "\n";
