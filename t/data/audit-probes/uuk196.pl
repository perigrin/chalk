my @x = (1, 2); my @l = map { $_ // "u" } @x[0, 1], do { $x[0] = 9; "d" }; print join(",", @l), "\n";
