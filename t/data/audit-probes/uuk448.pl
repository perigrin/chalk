my $x = "a"; my @l = map { $_ // "u" } sprintf("%s", $x), do { $x = 9; "d" }; print join(",", @l), "\n";
