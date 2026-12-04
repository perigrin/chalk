my @x = (3, 1, 2); my @o; push @o, (sort { $a <=> $b } @x), ($x[1] = 9); print join(",", map { $_ // "u" } @o), "\n";
