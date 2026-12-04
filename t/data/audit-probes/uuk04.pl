my $x = 1; my $z = 0; my @l = map { $_ // "u" } ($z ? 0 : $x), do { $x = 9; "d" }; print join(",", @l), "\n";
