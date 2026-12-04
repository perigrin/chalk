my $x = "ab"; my @l = map { $_ // "u" } length($x), do { $x = "zzz"; "d" }; print join(",", @l), "\n";
