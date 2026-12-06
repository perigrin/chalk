my $x = 1; print join(",", map { $x **= 2; $x <<= 1; $_ // "u" } $x), "\n";
