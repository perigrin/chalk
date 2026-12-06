my $x = 1; sub c { $x = 9; "c" } sub g { c(); join(",", map { $_ // "u" } @_) } print g($x += 0), "\n";
