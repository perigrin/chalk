my %x = (k => 1); sub c { $x{k} = 9; "c" } sub g { c(); join(",", map { $_ // "u" } @_) } print g(%x{"k"}), "\n";
