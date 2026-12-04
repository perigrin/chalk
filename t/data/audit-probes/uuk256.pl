my @x = (1, 2); my $i = 0; my @l = map { $_ // "u" } $x[$i], do { $x[0] = 9; "d" }; print join(",", @l), "\n";
