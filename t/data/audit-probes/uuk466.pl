my $x = "ab"; my @l = map { $_ // "u" } substr($x, 0, 1), do { $x = "zz"; "d" }; print join(",", @l), "\n";
