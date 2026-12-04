our $x = 1; my @l = map { $_ // "u" } ${*x{SCALAR}}, do { $x = 9; "d" }; print join(",", @l), "\n";
