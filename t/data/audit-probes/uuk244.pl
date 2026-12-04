my @x = (1, 2); my @l = map { $_ // "u" } $x[1], do { splice(@x, 0, 0, 7); "d" }; print join(",", @l), "\n";
