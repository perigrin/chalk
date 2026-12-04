my $x = 1; my @l = map { $_ // "u" } (1, $x)[1], do { $x = 9; "d" }; print join(",", @l), "\n";
