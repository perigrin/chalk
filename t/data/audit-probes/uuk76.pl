my $x = 1; my @l = map { $_ // "u" } (($x) x 1), do { $x = 9; "d" }; print join(",", @l), "\n";
