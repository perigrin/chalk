my $x = "a"; my @l = map { $_ // "u" } lc($x =~ s/a/B/r), do { $x = 9; "d" }; print join(",", @l), "\n";
