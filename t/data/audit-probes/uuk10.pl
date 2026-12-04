my $x = 1; my $z = 1; my @l = map { $_ // "u" } ($z ? $x : 0), do { $x = 9; "d" }; print join(",", @l), "\n";
