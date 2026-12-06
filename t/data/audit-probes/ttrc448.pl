my %x = (k => 1); sub c { delete $x{k}; "c" } print join(",", map { c(); $_ // "u" } exists $x{k}), "\n";
