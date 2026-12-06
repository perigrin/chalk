my %x = (k => 1); print join(",", map { $x{j} = 5; $_ // "u" } $x{k}), "\n";
