my $x = "a"; my @l = map { $_ // "u" } scalar reverse($x), do { $x = 9; "d" }; print join(",", @l), "\n";
