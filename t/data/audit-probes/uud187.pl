my @a = (1,2,3); my @l = (map({ ($_) } @a), $a[1] = 9); print join(",", map { $_ // "u" } @l), "\n";
