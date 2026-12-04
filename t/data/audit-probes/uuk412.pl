my $x = "a"; my @l = map { $_ // "u" } ($x =~ s/a/b/gr), do { $x = 9; "d" }; print join(",", @l), "\n";
