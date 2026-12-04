my $x = "ab"; my @l = map { $_ // "u" } ($x =~ /(a)/)[0], do { $x = "zz"; "d" }; print join(",", @l), "\n";
