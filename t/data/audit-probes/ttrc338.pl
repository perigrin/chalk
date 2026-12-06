my $x = "a"; sub rv { return $x } sub c { $x = 9; "c" } sub g { join(",", map { $_ // "u" } @_) } print g(rv(), c()), "\n";
