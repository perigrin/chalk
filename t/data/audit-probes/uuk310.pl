my @x = (1); my @l = map { $_ // "u" } $x[3], do { $x[3] = 9; "d" }; print join(",", @l), "\n";
