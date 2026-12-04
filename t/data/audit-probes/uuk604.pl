my $x = 1; my @l = map { $_ // "u" } grep({ 1 } $x), do { $x = 9; "d" }; print join(",", @l), "\n";
