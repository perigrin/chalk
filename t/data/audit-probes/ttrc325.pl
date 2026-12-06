my $x = "a"; sub rv { $x } sub c { $x = 9; "c" } sub g { c(); join(",", map { $_ // "u" } @_) } print g(rv()), "\n";
