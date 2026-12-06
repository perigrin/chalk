my $x = "a"; my $k = 1; sub c { $x = 9; "c" } sub g { join(",", map { $_ // "u" } @_) } print g($k ? $x : "d", c()), "\n";
