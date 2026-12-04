our $x = 1; my @l = map { $_ // "u" } (local $x = 5), do { $x = 9; "d" }; print join(",", @l), "\n";
