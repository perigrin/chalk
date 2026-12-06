my %x = (k => 1); sub c { $x{k} = 9; "c" } print join(",", map { c(); $_ // "u" } delete $x{k}), "\n";
