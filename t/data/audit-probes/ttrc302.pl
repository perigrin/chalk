my $x = "a"; my $cp; sub c { $cp = 9; "c" } sub g { join(",", map { $_ // "u" } @_) } print g(($cp = $x), c()), "\n";
