my $x = 1; my @l = map { $_ // "u" } reverse($x, 2), do { $x = 9; "d" }; print join(",", @l), "\n";
