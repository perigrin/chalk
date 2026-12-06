my @x; my @l = ($x[0][0]++, $x[0][0]++, $x[0][0]); print join(",", map { $_ // "u" } @l), "\n";
