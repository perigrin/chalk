my $x = "a"; my @l = map { $_ // "u" } ($x =~ s/a/b/r), do { my $q = 1; "d" }; print join(",", @l), "\n";
