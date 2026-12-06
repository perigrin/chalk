my $x = 1; print join(",", map { $x++; $_ // "u" } $x), "\n";
