my $x = 1; my @l = map { $_ // "u" } do { 1; $x }, do { $x = 9; "d" }; print join(",", @l), "\n";
