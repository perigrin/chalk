my @x = (1, 2); my @l = map { $_ // "u" } $x[-1], do { push @x, 9; "d" }; print join(",", @l), "\n";
