my %x = (k => 1); sub c { %x = (j => 2); "c" } print join(",", map { c(); $_ // "u" } keys %x), "\n";
