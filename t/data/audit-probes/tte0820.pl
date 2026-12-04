my ($x, $y) = (1, 2); my @o; push @o, ($x, $y), ($y = 9); print join(",", map { $_ // "u" } @o), "\n";
