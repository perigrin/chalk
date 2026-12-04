my $x = 1; my @l = map { $_ // "u" } wantarray(), do { $x = 9; "d" }; print join(",", @l), "\n";
