my $x = "a"; my @l = map { $_ // "u" } reverse($x), do { $x = 9; "d" }; print join(",", @l), "\n";
