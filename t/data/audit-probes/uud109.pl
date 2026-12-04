my @a = (1,2,3); my @l = ($a[0], unshift @a, 9); print join(",", map { $_ // "u" } @l), "\n";
