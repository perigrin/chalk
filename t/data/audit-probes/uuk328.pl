our $x = 1; my @l = map { $_ // "u" } ${"x"}, do { $x = 9; "d" }; print join(",", @l), "\n";
