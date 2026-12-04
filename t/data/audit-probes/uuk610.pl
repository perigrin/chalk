my $x = 1; my @l = map { $_ // "u" } sort($x), do { $x = 9; "d" }; print join(",", @l), "\n";
