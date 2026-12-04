my $x = "a"; my $w = 0; my @l = map { $_ // "u" } ($x =~ s/a/b/r), do { $w = 9; "d" }; print join(",", @l), "\n";
