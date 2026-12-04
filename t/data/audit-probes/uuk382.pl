my $x = "a"; my @l = map { $_ // "u" } ($x =~ tr/a/b/r), do { $x = 9; "d" }; print join(",", @l), "\n";
