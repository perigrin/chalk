my @x = (1, 2); my @o; push @o, (map { $_ } @x), ($x[0] = 9); print join(",", map { $_ // "u" } @o), "\n";
