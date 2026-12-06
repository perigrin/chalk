my $x = 1; print join(",", map { $x = $x + 1 for 1 .. 3; $_ // "u" } $x), "\n";
