my $x = 1; my @l = map { $_ // "u" } (my $t = $x), do { $x = 9; "d" }; print join(",", @l), "\n";
