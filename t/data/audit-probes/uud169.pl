my @a = (1,2,3); my @l = (grep({ $_ > 1 } @a), $a[1] = 9); print join(",", map { $_ // "u" } @l), "\n";
