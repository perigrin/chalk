my @x = (1, 2); my @o; push @o, $x[0], ($x[0] = 9); print join(",", map { $_ // "u" } @o), "\n";
