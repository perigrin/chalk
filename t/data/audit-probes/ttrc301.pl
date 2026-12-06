my $x = "a"; my $cp; sub c { $cp = 9; "c" } sub g { c(); join(",", map { $_ // "u" } @_) } print g(($cp = $x)), "\n";
