my @x = (1, 2); my @l = map { $_ // "u" } @x, do { unshift @x, 9; "d" }; print join(",", @l), "\n";
