my %x = (k => 1); sub c { delete $x{k}; "c" } sub g { c(); join(",", map { $_ // "u" } @_) } print g(exists $x{k}), "\n";
