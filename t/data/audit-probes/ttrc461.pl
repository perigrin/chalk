my %x = (k => 1); sub c { $x{k} = 9; "c" } print join(",", map { $_ // "u" } values %x, c()), "\n";
