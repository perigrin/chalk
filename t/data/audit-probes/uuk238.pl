my @x = (2, 1); my @l = map { $_ // "u" } $x[1], do { @x = sort @x; "d" }; print join(",", @l), "\n";
