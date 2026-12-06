my $x = "a"; my $k = 1; sub c { $x = 9; "c" } sub g { c(); join(",", map { $_ // "u" } @_) } print g($k ? $x : "d"), "\n";
