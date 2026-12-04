my $x = "ab"; my @l = map { $_ // "u" } ($x =~ /(a)/), do { $x = "zz"; "d" }; print join(",", @l), "\n";
