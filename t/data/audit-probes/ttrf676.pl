my %x = (k => 1); print join(",", map { $x{k} = 9; $_ // "u" } values %x), "\n";
