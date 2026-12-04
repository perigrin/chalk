my @x = (1, 2); my @l = map { $_ // "u" } $x[$#x], do { push @x, 9; "d" }; print join(",", @l), "\n";
