my $x = "ab"; my @l = map { $_ // "u" } split(//, $x), do { $x = "zz"; "d" }; print join(",", @l), "\n";
