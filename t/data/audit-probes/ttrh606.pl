my @x = (1); my @l = ($x[0]++, $x[0]++, $x[0]); print join(",", map { $_ // "u" } @l), "\n";
