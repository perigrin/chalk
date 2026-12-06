my %x = (k => 1); sub c { %x = (j => 2); "c" } print join(",", map { $_ // "u" } keys %x, c()), "\n";
