my $x = 1; sub rx { return $x } my @l = map { $_ // "u" } rx(), do { $x = 9; "d" }; print join(",", @l), "\n";
