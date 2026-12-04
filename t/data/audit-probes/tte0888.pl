my @x = (1, 2); my @o; push @o, (grep { 1 } @x), ($x[0] = 9); print join(",", map { $_ // "u" } @o), "\n";
