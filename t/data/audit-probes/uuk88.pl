my $x = 1; my @l = map { $_ // "u" } ($x = $x), do { $x = 9; "d" }; print join(",", @l), "\n";
