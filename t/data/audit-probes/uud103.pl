my @a = (1,2,3); my @l = ($a[0], shift @a); print join(",", map { $_ // "u" } @l), "\n";
