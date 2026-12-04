my $x = 1; sub rx { return $x } sub c { $x = 9; "c" } sub f { join ",", map { $_ // "u" } @_ } print f(rx(), c()), "\n";
