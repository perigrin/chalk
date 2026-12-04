my $x = "a"; my @l = map { $_ // "u" } join("", $x), do { $x = 9; "d" }; print join(",", @l), "\n";
