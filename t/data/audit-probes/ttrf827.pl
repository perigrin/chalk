my $x = 1; print join(",", map { eval { $x = 9; die "d\n" }; $_ // "u" } $x), "\n";
