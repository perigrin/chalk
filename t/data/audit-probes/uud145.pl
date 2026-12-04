my @a = (1,2,3); my @l = ((1, @a)[2], $a[1] = 9); print join(",", map { $_ // "u" } @l), "\n";
