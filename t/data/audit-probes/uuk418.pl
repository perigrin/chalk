my $x = "a"; my @l = map { $_ // "u" } ("q" =~ s/q/b/r), do { $x = 9; "d" }; print join(",", @l), "\n";
