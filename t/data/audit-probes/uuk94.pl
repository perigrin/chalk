my $x = 1; my @l = map { $_ // "u" } ($x += 0), do { $x = 9; "d" }; print join(",", @l), "\n";
