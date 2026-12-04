my @a = (1,2,3); my @l = (shift(@a), $a[0] = 9); print join(",", map { $_ // "u" } @l), "\n";
