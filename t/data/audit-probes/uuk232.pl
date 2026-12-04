my @x = (1, 2); my @l = map { $_ // "u" } $x[1], do { @x = reverse @x; "d" }; print join(",", @l), "\n";
