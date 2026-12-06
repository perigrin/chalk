my %x = (k => 1); sub c { delete $x{k}; "c" } print join(",", map { $_ // "u" } exists $x{k}, c()), "\n";
