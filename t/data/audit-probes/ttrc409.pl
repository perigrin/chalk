my @x = (1, 2); sub c { $x[1] = 9; "c" } sub g { c(); join(",", map { $_ // "u" } @_) } print g($x[$#x]), "\n";
