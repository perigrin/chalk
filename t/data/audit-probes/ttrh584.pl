my @x; my @l = ($x[2]++, $x[2]++, $x[2]); print join(",", map { $_ // "u" } @l), "\n";
