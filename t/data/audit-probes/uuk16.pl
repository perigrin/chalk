my $x = 1; my $y = 2; my $z = 1; my @l = map { $_ // "u" } ($z ? $x : $y), do { $x = 9; "d" }; print join(",", @l), "\n";
