my $x = "a"; my @l = map { $_ // "u" } uc($x), do { $x = 9; "d" }; print join(",", @l), "\n";
