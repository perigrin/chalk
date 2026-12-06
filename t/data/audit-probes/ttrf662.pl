my %x = (k => 1); print join(",", map { $_++ for values %x; $_ // "u" } $x{k}), "\n";
